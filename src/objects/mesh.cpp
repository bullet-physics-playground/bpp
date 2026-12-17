/**
 * @file mesh.cpp
 * @brief Implementation of the assimp-backed triangle mesh.
 */

#ifdef WIN32_VC90
#pragma warning(disable : 4251)
#endif

#ifdef HAS_LIB_ASSIMP

#include <vector>
#include "glutils.h"
#include "mesh.h"
#include "shadowmap.h"

#ifdef WIN32
#include <windows.h>
#endif

#include <QDebug>
#include <QDir>
#include <QFileInfo>
#include <QStandardPaths>
#include <QCoreApplication>
#include <QTextStream>
#include <QCryptographicHash>

#include <stdexcept>

// assimp include files. These three are usually needed.
#include <assimp/cimport.h>
#include <assimp/postprocess.h>
#include <assimp/scene.h>

#include "BulletCollision/CollisionShapes/btConvexTriangleMeshShape.h"

using namespace std;

#include <luabind/adopt_policy.hpp>
#include <luabind/operator.hpp>

QHash<QString, std::shared_ptr<MeshCacheEntry>> Mesh::_meshCache;

/**
 * @brief Draws each triangle of a concave shape as Bullet walks over it.
 *
 * Handed to btConcaveShape::processAllTriangles(), which calls back once per
 * triangle.
 */
class GlDrawcallback : public btTriangleCallback {

public:
  bool m_wireframe; ///< Unused; the triangles are always drawn filled.

  /**
   * @brief Constructs the callback.
   */
  GlDrawcallback() : m_wireframe(false) {}

  /**
   * @brief Emits one triangle, with a normal, facing both ways.
   *
   * The three vertices are emitted twice in opposite winding orders so the
   * surface is lit and visible from either side.
   *
   * @param triangle      The triangle's three vertices.
   * @param partId        Sub-part the triangle came from. Unused.
   * @param triangleIndex Index within that sub-part. Unused.
   */
  virtual void processTriangle(btVector3 *triangle, int partId,
                               int triangleIndex) {

    (void)triangleIndex;
    (void)partId;

    btVector3 n = (triangle[1] - triangle[0]).cross(triangle[2] - triangle[0]);
    n.normalize();

    glBegin(GL_TRIANGLES);
    glNormal3d(n.x(), n.y(), n.z());
    glVertex3d(triangle[0].getX(), triangle[0].getY(), triangle[0].getZ());
    glVertex3d(triangle[1].getX(), triangle[1].getY(), triangle[1].getZ());
    glVertex3d(triangle[2].getX(), triangle[2].getY(), triangle[2].getZ());
    glNormal3d(-n.x(), -n.y(), -n.z());
    glVertex3d(triangle[2].getX(), triangle[2].getY(), triangle[2].getZ());
    glVertex3d(triangle[1].getX(), triangle[1].getY(), triangle[1].getZ());
    glVertex3d(triangle[0].getX(), triangle[0].getY(), triangle[0].getZ());
    glEnd();
  }
};

/**
 * @brief Collects the triangles of a concave shape for POV-Ray export.
 *
 * Handed to btConcaveShape::processAllTriangles(), which calls back once per
 * triangle; the collected vertices are then written out as a @c mesh2 block.
 */
class POVSaveCallback : public btTriangleCallback {

public:
  QList<btVector3> v1;  ///< First vertex of each triangle.
  QList<btVector3> v2;  ///< Second vertex of each triangle.
  QList<btVector3> v3;  ///< Third vertex of each triangle.
  QList<int> idx;       ///< Each triangle's index within its sub-part.
  QCryptographicHash hash{QCryptographicHash::Sha1};  ///< Running content hash.
  bool collect = true;  ///< Keep the vertices (false: only hash them).

  /**
   * @brief Constructs an empty collector.
   */
  POVSaveCallback() {}

  /**
   * @brief Records one triangle's vertices and index, feeding them to the
   * running content hash in the same pass.
   * @param triangle      The triangle's three vertices.
   * @param partId        Sub-part the triangle came from. Unused.
   * @param triangleIndex Index within that sub-part.
   */
  virtual void processTriangle(btVector3 *triangle, int partId,
                               int triangleIndex) {
    (void)partId;
    (void)triangleIndex;

    if (collect) {
      v1.append(triangle[0]);
      v2.append(triangle[1]);
      v3.append(triangle[2]);
      idx.append(triangleIndex);
    }

    // Hash all nine coordinates contiguously (x,y,z are laid out back-to-back).
    hash.addData(QByteArray::fromRawData(reinterpret_cast<const char *>(&triangle[0].x()),
                                         3 * sizeof(btScalar)));
    hash.addData(QByteArray::fromRawData(reinterpret_cast<const char *>(&triangle[1].x()),
                                         3 * sizeof(btScalar)));
    hash.addData(QByteArray::fromRawData(reinterpret_cast<const char *>(&triangle[2].x()),
                                         3 * sizeof(btScalar)));
  }

  /**
   * @brief Finalises and returns the content hash as hex.
   */
  QString resultHash() const {
    return QString::fromLatin1(hash.result().toHex());
  }
};

Mesh::Mesh(const QString &filename, btScalar mass, bool centerOfMass) {
  m_filename = filename;
  m_mass = mass;
  m_mesh = nullptr;
  m_shape = nullptr;
  m_scene = nullptr;

  setColor(127, 127, 127);

  if (!filename.isNull())
    loadFile(filename, mass, centerOfMass);
}

Mesh::Mesh(const QString &filename, bool centerOfMass) {
  m_filename = filename;
  m_mass = 0;
  m_mesh = nullptr;
  m_shape = nullptr;
  m_scene = nullptr;

  setColor(127, 127, 127);

  if (!filename.isNull())
    loadFile(filename, 0, centerOfMass);
}

Mesh::Mesh() {
  m_filename = QString();
  m_mass = 0;
  m_mesh = new btTriangleMesh();
  m_shape = new btGImpactMeshShape(m_mesh);
  m_scene = nullptr;
  shape = m_shape;
  _shapeFromLua = true;   // (a Mesh looks after its own shape: Object never frees it)
  _comOffset = btVector3(0, 0, 0);
  m_ownsShape = true;
  m_ownsMesh = true;

  setColor(127, 127, 127);
  setMass(0);
}

// Display lists of meshes that have gone, deleted the next time a mesh is
// drawn (when their GL context is sure to be current).
struct DeadGlList {
  const void *ctx;
  unsigned epoch;
  unsigned int list;
};
static std::vector<DeadGlList> s_deadGlLists;

Mesh::~Mesh() {
  if (m_glList != 0)
    s_deadGlLists.push_back(DeadGlList{m_glListContext, m_glListEpoch, m_glList});
  // Retired geometry goes before the current geometry: a retired shape may
  // still point into the current mesh, and the current shape may still point
  // into a mesh that setTriangleMesh() had to retire.
  for (btCollisionShape *s : _retiredShapes)
    delete s;
  _retiredShapes.clear();
  if (m_ownsShape)
    delete m_shape;
  if (m_ownsMesh)
    delete m_mesh;
  for (btTriangleMesh *mesh : _retiredMeshes)
    delete mesh;
  m_shape = nullptr;
  m_mesh = nullptr;
  m_scene = nullptr;
  // (not the motion state of a body a script handed in: Lua owns it)
  if (body && _ownsBody && body->getMotionState()) {
    Object::freeMotionState(body->getMotionState());
  }
}

/**
 * @brief Finds a model file, trying the places bpp's own models live.
 *
 * An absolute path is taken as it stands. A relative one is tried against the
 * working directory first, then next to the executable, one and two levels
 * above it, and finally under @c /usr/share/bpp, so a demo script works
 * whether bpp was run from the build tree or from an install.
 *
 * @param filename The file to find.
 * @return An absolute path to the file, or @p filename unchanged if it was
 *         not found anywhere.
 */
static QString locateMeshFile(const QString &filename) {
  QFileInfo fi(filename);
  if (fi.isAbsolute()) {
    return filename;
  }
  if (fi.exists()) {
    return QDir::toNativeSeparators(fi.absoluteFilePath());
  }

  QString appDir = QCoreApplication::applicationDirPath();
  QFileInfo appDirFi(QDir(appDir).filePath(filename));
  if (appDirFi.exists()) {
    return QDir::toNativeSeparators(appDirFi.absoluteFilePath());
  }

  QFileInfo parentDirFi(QDir(appDir + "/..").filePath(filename));
  if (parentDirFi.exists()) {
    return QDir::toNativeSeparators(parentDirFi.absoluteFilePath());
  }

  QFileInfo grandparentDirFi(QDir(appDir + "/../..").filePath(filename));
  if (grandparentDirFi.exists()) {
    return QDir::toNativeSeparators(grandparentDirFi.absoluteFilePath());
  }

  QFileInfo installFi(QDir("/usr/share/bpp").filePath(filename));
  if (installFi.exists()) {
    return QDir::toNativeSeparators(installFi.absoluteFilePath());
  }

  return filename;
}

void Mesh::loadFile(const QString &filename, btScalar mass,
                    bool centerOfMass) {
  m_filename = filename;
  m_mass = mass;
  _povHashValid = false; // geometry (re)loaded: hash must be recomputed

  QString resolvedPath = locateMeshFile(filename);
  QString absPath = QFileInfo(resolvedPath).absoluteFilePath();
  QString cacheKey = absPath + QString(centerOfMass ? "?cog=1" : "?cog=0");

  if (_meshCache.contains(cacheKey)) {
    auto entry = _meshCache.value(cacheKey);
    m_shape = entry->m_shape;
    m_mesh = entry->m_mesh;
    m_scene = entry->m_scene;
    shape = m_shape;
    _comOffset = entry->m_comOffset;
  } else {
    const aiScene *scene =
        aiImportFile(absPath.toUtf8().constData(), aiProcessPreset_TargetRealtime_Fast);

    if (!scene) {
      throw std::runtime_error(
          QString("Could not load mesh file: %1").arg(filename).toStdString());
    }

    if (scene->mNumMeshes == 0) {
      throw std::runtime_error(
          QString("Mesh file has no meshes: %1").arg(filename).toStdString());
    }

    const struct aiMesh *amesh = scene->mMeshes[0];

    // Collect all vertices
    QVector<btVector3> verts;
    verts.reserve(amesh->mNumVertices);
    for (unsigned int i = 0; i < amesh->mNumVertices; ++i)
      verts.append(btVector3(amesh->mVertices[i].x, amesh->mVertices[i].y,
                             amesh->mVertices[i].z));

    // Compute center of mass from tetrahedra (origin, v0, v1, v2)
    btVector3 cog(0, 0, 0);
    if (centerOfMass) {
      double totalVolume = 0;
      for (unsigned int t = 0; t < amesh->mNumFaces; ++t) {
        const struct aiFace *face = &amesh->mFaces[t];
        if (face->mNumIndices < 3)
          continue;
        btVector3 v0 = verts[face->mIndices[0]];
        btVector3 v1 = verts[face->mIndices[1]];
        btVector3 v2 = verts[face->mIndices[2]];
        double vol = v0.cross(v1).dot(v2) / 6.0;
        cog += (v0 + v1 + v2) / 4.0 * vol;
        totalVolume += vol;
      }
      if (totalVolume != 0)
        cog /= totalVolume;
    }

    btTriangleMesh *triMesh = new btTriangleMesh();
    for (unsigned int t = 0; t < amesh->mNumFaces; ++t) {
      const struct aiFace *face = &amesh->mFaces[t];

      GLenum face_mode;

      switch (face->mNumIndices) {
      case 1:
        face_mode = GL_POINTS;
        break;
      case 2:
        face_mode = GL_LINES;
        break;
      case 3:
        face_mode = GL_TRIANGLES;
        break;
      default:
        face_mode = GL_POLYGON;
        break;
      }

      assert(face_mode == GL_TRIANGLES);

      int i0 = face->mIndices[0];
      int i1 = face->mIndices[1];
      int i2 = face->mIndices[2];

      triMesh->addTriangle(verts[i0] - cog, verts[i1] - cog,
                           verts[i2] - cog);
    }

    auto entry = std::make_shared<MeshCacheEntry>();
    entry->m_scene = scene;
    entry->m_mesh = triMesh;
    entry->m_shape = new btGImpactMeshShape(triMesh);
    entry->m_shape->updateBound();
    entry->m_comOffset = cog;

    _meshCache.insert(cacheKey, entry);

    m_shape = entry->m_shape;
    m_mesh = entry->m_mesh;
    m_scene = entry->m_scene;
    _comOffset = cog;
  }

  shape = m_shape;
  _shapeFromLua = true;   // (the mesh cache's, shared: Object never frees it)

  btQuaternion qtn;
  btTransform trans;
  btDefaultMotionState *motionState = nullptr;

  trans.setIdentity();
  qtn.setEuler(0.0, 0.0, 0.0);
  trans.setRotation(qtn);
  trans.setOrigin(btVector3(0, 0, 0));
  motionState = new btDefaultMotionState(trans);

  btVector3 inertia;
  m_shape->calculateLocalInertia(mass, inertia);
  body = new btRigidBody(mass, motionState, m_shape, inertia);
}

// What a script's mesh.shape = ... and mesh.mesh = ... call: the mesh keeps
// the Lua value alive as long as it uses it (see Object::keepLua()).
static void luaMeshSetShape(Mesh &m, const luabind::object &s) {
  btGImpactMeshShape *p = nullptr;
  if (s.is_valid() && luabind::type(s) != LUA_TNIL)
    p = luabind::object_cast<btGImpactMeshShape *>(s);
  btCollisionShape *old = m.getShape();
  btRigidBody *body = m.getRigidBody();
  if (old != nullptr && old != p && body != nullptr && body->getCollisionShape() == old)
    m.retireLua(Object::KEEP_SHAPE);
  m.setShape(p, true);
  m.keepLua(Object::KEEP_SHAPE, s);
}

static void luaMeshSetTriangleMesh(Mesh &m, const luabind::object &t) {
  btTriangleMesh *p = nullptr;
  if (t.is_valid() && luabind::type(t) != LUA_TNIL)
    p = luabind::object_cast<btTriangleMesh *>(t);
  m.setTriangleMesh(p, true);
  m.keepLua(Object::KEEP_MESH, t);
}

void Mesh::luaBind(lua_State *s) {
  using namespace luabind;

module(s)[class_<Mesh, Object>("Mesh")
                 .def(constructor<>(), adopt(result))
                 .def(constructor<QString>(), adopt(result))
                 .def(constructor<QString, bool>(), adopt(result))
                 .def(constructor<QString, btScalar>(), adopt(result))
                 .def(constructor<QString, btScalar, bool>(), adopt(result))
                 .def(tostring(const_self))

                 .property("shape", &Mesh::getShape, &luaMeshSetShape,
                           dependency(result, _1))
                 .property("mesh", &Mesh::getTriangleMesh,
                           &luaMeshSetTriangleMesh, dependency(result, _1))
                 .def(const_self == const_self)

  ];
}

QString Mesh::toString() const { return QString("Mesh"); }

QString Mesh::toMesh2(QByteArray *out) const {
  if (m_shape == nullptr) return QString();

  POVSaveCallback pov;
  pov.collect = (out != nullptr);
  // (every triangle: Bullet's own "everything" box; 1e99 overflowed a float)
  btVector3 pminaabb(-BT_LARGE_FLOAT, -BT_LARGE_FLOAT, -BT_LARGE_FLOAT);
  btVector3 pmaxaabb(BT_LARGE_FLOAT, BT_LARGE_FLOAT, BT_LARGE_FLOAT);
  btConcaveShape *concaveMesh = (btConcaveShape *)m_shape;
  concaveMesh->processAllTriangles(&pov, pminaabb, pmaxaabb);

  const QString hash = pov.resultHash();
  if (out == nullptr) return hash;

  QTextStream stream(out);
  // Six significant digits is ample for rendering geometry and cuts the text
  // output (and parse time) roughly in half versus full double precision.
  stream.setRealNumberPrecision(6);
  stream.setRealNumberNotation(QTextStream::SmartNotation);

  stream << "#ifndef (mesh_" << hash << "_included)\n";
  stream << "#declare mesh_" << hash << "_included = 1;\n\n";

  if (pov.v1.length() > 0) {
    stream << "#declare mesh_" << hash << " = mesh2 {\n";
    stream << "  vertex_vectors {\n";
    stream << "    " << pov.v1.length() * 3 << ", ";
    for (int i = 0; i < pov.v1.length(); ++i) {
      stream << "<" << pov.v1.at(i).x() << "," << pov.v1.at(i).y() << ","
             << -pov.v1.at(i).z() << ">";
      stream << "<" << pov.v2.at(i).x() << "," << pov.v2.at(i).y() << ","
             << -pov.v2.at(i).z() << ">";
      stream << "<" << pov.v3.at(i).x() << "," << pov.v3.at(i).y() << ","
             << -pov.v3.at(i).z() << ">";
      if (i != pov.v1.length() - 1)
        stream << ", \n";
    }
    stream << " }\n";

    stream << "  face_indices {" << "\n";
    stream << "    " << pov.v1.length() << ", ";
    for (int i = 0; i < pov.v1.length(); ++i) {
      stream << "<" << i * 3 << "," << i * 3 + 1 << "," << i * 3 + 2 << ">";
      if (i != pov.v1.length() - 1)
        stream << ", \n";
    }
    stream << " }\n";

    stream << "}\n";
  } else {
    stream << "union {}\n"; // empty object in case of empty mesh
  }
  stream << "#end\n";
  stream.flush();

  return hash;
}

QString Mesh::toPOV(const QString &sceneDir) const {
  if (body != nullptr && body->getMotionState() != nullptr) {
    btTransform trans;
    body->getMotionState()->getWorldTransform(trans);
    if (placed)               // (in a world drawn elsewhere: moved there, as on the screen)
      trans = place * trans;
    trans.getOpenGLMatrix(matrix);
    povMatrixFromGL(matrix, matrix);
  }

  QByteArray data;
  QTextStream s(&data);

  if (m_shape != nullptr && body != nullptr &&
      body->getMotionState() != nullptr) {
    if (mPreSDL.isNull()) {
      // The hash alone first (one cheap walk, nothing formatted): exported
      // every frame, a mesh's .inc is usually there already. Only a new one
      // is walked again and formatted into its mesh2 blob. The hash is
      // cached so a mesh whose geometry did not change is not re-walked
      // triangle by triangle on every exported frame.
      if (!_povHashValid) {
        _povMeshHash = toMesh2(nullptr);
        _povHashValid = true;
      }
      const QString hash = _povMeshHash;

      QString incfile = sceneDir + QDir::separator() + "mesh_" + hash + ".inc";

      QFileInfo check_file(incfile);
      if (!check_file.exists() && !check_file.isFile()) {
        QByteArray buffer;
        toMesh2(&buffer);
        QFile file(incfile);
        if (file.open(QIODevice::ReadWrite)) {
          file.write(buffer);
          file.close();
        } else {
          qDebug() << "unable to create " << incfile;
        }
      }

      s << "#include \"" + check_file.fileName() + "\"" << "\n"
        << "\n";
      s << "object { mesh_" + hash << "\n";
    } else {
      s << mPreSDL << "\n";
    }

    if (!mSDL.isNull()) {
      s << mSDL << "\n";
    } else {
      povPigment(&s);
    }

    if (!mCastShadow)
      s << "  no_shadow" << "\n";

    s << "  matrix <" << matrix[0] << "," << matrix[1] << "," << matrix[2]
      << "," << "\n"
      << "          " << matrix[4] << "," << matrix[5] << "," << matrix[6]
      << "," << "\n"
      << "          " << matrix[8] << "," << matrix[9] << "," << matrix[10]
      << "," << "\n"
      << "          " << matrix[12] << "," << matrix[13] << "," << matrix[14]
      << ">" << "\n";

    if (mPostSDL.isNull()) {
      s << "}" << "\n"
        << "\n";
    } else {
      s << mPostSDL << "\n"
        << "\n";
    }
  }

  s.flush();
  return QString::fromStdString(data.toStdString());
}

void Mesh::renderInLocalFrame(btVector3 &minaabb, btVector3 &maxaabb) {
  (void)minaabb;
  (void)maxaabb;

  GLfloat no_mat[] = {0.0, 0.0, 0.0, 1.0};
  GLfloat mat_ambient[] = {(GLfloat)(color[0] / 255.0),
                           (GLfloat)(color[1] / 255.0),
                           (GLfloat)(color[2] / 255.0), 1.0};
  GLfloat mat_diffuse[] = {0.5, 0.5, 0.5, 1.0};
  GLfloat mat_specular[] = {0.0, 0.0, 0.0, 1.0};
  // GLfloat no_shininess[] = { 0.0 };
  // GLfloat low_shininess[] = { 5.0 };
  GLfloat high_shininess[] = {100.0};
  // GLfloat mat_emission[] = {0.3, 0.2, 0.2, 0.0};

  glMaterialfv(GL_FRONT, GL_AMBIENT, mat_ambient);
  glMaterialfv(GL_FRONT, GL_DIFFUSE, mat_diffuse);
  glMaterialfv(GL_FRONT, GL_SPECULAR, mat_specular);
  glMaterialfv(GL_FRONT, GL_SHININESS, high_shininess);
  glMaterialfv(GL_FRONT, GL_EMISSION, no_mat);
  glApplyColor();

  // See-through, and lit by the fixed-function pipeline (shadows off): its
  // back lit as its front, as the scene shader does. Without this that
  // pipeline lights the back of a surface from the wrong side, so a closed
  // mesh's far side, seen through the near one, comes out dark; and as the
  // two are blended in the order the triangles come, whole triangles of it
  // showed over the near side (the Digi-Comp II's plate in Babbage's Hall).
  // (Meshes only: their triangles are wound alike, which two-sided lighting
  // goes by, where glutils.cpp's spheres and cylinders are not. Nothing
  // changes with the shader bound, or in the shadow map's depth pass, which
  // has lighting off, or its record.)
  struct TwoSided {
    bool on;
    explicit TwoSided(bool o) : on(o) {
      if (on)
        glLightModeli(GL_LIGHT_MODEL_TWO_SIDE, GL_TRUE);
    }
    ~TwoSided() {
      if (on)
        glLightModeli(GL_LIGHT_MODEL_TWO_SIDE, GL_FALSE);
    }
  } twoSided(transparency > 0.0 && !glSceneShaderBound() &&
             !glRecordingList() && glIsEnabled(GL_LIGHTING));

  // Replay the cached display list, (re)building it when there's none yet
  // for this GL context or the geometry has changed since it was built.
  const void *ctx = glCacheContext();
  if (ctx == nullptr) {                 // no context to keep a list in
    drawTriangles();
    return;
  }
  if (!s_deadGlLists.empty()) {
    for (size_t k = 0; k < s_deadGlLists.size(); ++k)
      if (s_deadGlLists[k].ctx == ctx && s_deadGlLists[k].epoch == glCacheEpoch())
        glDeleteLists(s_deadGlLists[k].list, 1);
    s_deadGlLists.clear();              // (lists of a context that's gone went with it)
  }
  const void *source = m_scene != nullptr ? (const void *)m_scene
                                          : (const void *)m_shape;
  int triangles = m_mesh != nullptr ? m_mesh->getNumTriangles() : -1;
  if (m_glList != 0 && (m_glListContext != ctx || m_glListEpoch != glCacheEpoch() ||
                        m_glListSource != source || m_glListTriangles != triangles)) {
    if (m_glListContext == ctx && m_glListEpoch == glCacheEpoch())
      glDeleteLists(m_glList, 1);
    m_glList = 0;
  }
  // Inside another list (the shadow map's record), the triangles themselves:
  // OpenGL can't start a list there, and a call to this one would go wrong
  // once it's made again for new geometry.
  if (glRecordingList()) {
    drawTriangles();
    return;
  }
  if (m_glList == 0) {
    m_glList = glGenLists(1);
    if (m_glList == 0) {                // out of lists: draw directly
      drawTriangles();
      return;
    }
    m_glListContext = ctx;
    m_glListEpoch = glCacheEpoch();
    m_glListSource = source;
    m_glListTriangles = triangles;
    glNewList(m_glList, GL_COMPILE);
    drawTriangles();
    glEndList();
  }
  glCallList(m_glList);
}

void Mesh::drawTriangles() {
  if (m_scene != nullptr && m_scene->mMeshes != nullptr) {
    const struct aiMesh *mesh = m_scene->mMeshes[0];

    unsigned int i, t;

    for (t = 0; t < mesh->mNumFaces; ++t) {
      const struct aiFace *face = &mesh->mFaces[t];
      if (face != nullptr) {
        GLenum face_mode;

        switch (face->mNumIndices) {
        case 1:
          face_mode = GL_POINTS;
          break;
        case 2:
          face_mode = GL_LINES;
          break;
        case 3:
          face_mode = GL_TRIANGLES;
          break;
        default:
          face_mode = GL_POLYGON;
          break;
        }

        glBegin(face_mode);

        for (i = 0; i < face->mNumIndices; i++) {
          int index = face->mIndices[i];

          if (mesh->mColors[0] != nullptr)
            glColor4fv((GLfloat *)&mesh->mColors[0][index]);

          if (mesh->mNormals != nullptr)
            glNormal3fv(&mesh->mNormals[index].x);
          if (mesh->mTextureCoords[0] != nullptr)
            glTexCoord2fv(&mesh->mTextureCoords[0][index].x);
          glVertex3fv(&mesh->mVertices[index].x);
        }
        glEnd();
      }
    }
  } else if (m_shape != nullptr) {
    GlDrawcallback drawCallback;
    btVector3 aabbMin(-1e99, -1e99, -1e99);
    btVector3 aabbMax(1e99, 1e99, 1e99);
    btConcaveShape *concaveMesh = (btConcaveShape *)m_shape;
    concaveMesh->processAllTriangles(&drawCallback, aabbMin, aabbMax);
  }
}

btGImpactMeshShape *Mesh::getShape() const { return m_shape; }

// Whether a shape still reads its triangles from a mesh. Such a mesh must
// outlive the shape, so replacing it defers the deletion to ~Mesh().
static bool shapeUsesMesh(btCollisionShape *shape, btTriangleMesh *mesh) {
  btGImpactMeshShape *gimpact = dynamic_cast<btGImpactMeshShape *>(shape);
  return gimpact != nullptr && gimpact->getMeshInterface() == mesh;
}

void Mesh::setShape(btGImpactMeshShape *newShape, bool fromLua) {
  // (a shape a script handed in belongs to Lua: Lua frees it; a file's
  // shape belongs to the mesh cache, shared with every Mesh of that file;
  // one this Mesh made itself is kept until it goes, as its body may still
  // use it)
  if (m_shape != nullptr && m_shape != newShape && m_ownsShape)
    retireShape(m_shape);

  m_shape = newShape;
  shape = newShape;  // (Object's own pointer, so it never points at a deleted shape)
  m_shapeFromLua = fromLua && newShape != nullptr;
  _shapeFromLua = true;   // (a Mesh looks after its own shape: Object never frees it)
  // The new shape's ownership is no longer the default constructor's
  // direct allocation, so ~Mesh() must not delete it a second time.
  m_ownsShape = false;
  _povHashValid = false; // geometry changed: hash must be recomputed
}

btTriangleMesh *Mesh::getTriangleMesh() const { return m_mesh; }

void Mesh::setTriangleMesh(btTriangleMesh *mesh, bool fromLua) {
  // (a mesh a script handed in belongs to Lua: Lua frees it)
  if (m_mesh != nullptr && m_mesh != mesh && m_ownsMesh) {
    bool used = shapeUsesMesh(m_shape, m_mesh);
    for (btCollisionShape *s : _retiredShapes)
      used = used || shapeUsesMesh(s, m_mesh);
    if (used)
      _retiredMeshes.push_back(m_mesh);
    else
      delete m_mesh;
  }

  m_mesh = mesh;
  m_meshFromLua = fromLua && mesh != nullptr;
  // Same reasoning as setShape(): don't let ~Mesh() delete this again.
  m_ownsMesh = false;
  _povHashValid = false; // geometry changed: hash must be recomputed
}

void Mesh::setMass(btScalar _mass) {
  if (body != nullptr && m_shape != nullptr) {
    btVector3 inertia;
    m_shape->calculateLocalInertia(_mass, inertia);
    body->setMassProps(_mass, inertia);
  }
}

void Mesh::recreate(btDiscreteDynamicsWorld *world) {
  if (!m_filename.isNull() && body != nullptr && m_shape != nullptr) {
    if (world) {
      world->removeRigidBody(body);
    }
    if (body->getMotionState()) {
      Object::freeMotionState(body->getMotionState());
    }
    delete body;
    body = nullptr;

    btQuaternion qtn;
    btTransform trans;
    btDefaultMotionState *motionState = nullptr;

    trans.setIdentity();
    qtn.setEuler(0.0, 0.0, 0.0);
    trans.setRotation(qtn);
    trans.setOrigin(btVector3(0, 0, 0));
    motionState = new btDefaultMotionState(trans);

    btVector3 inertia;
    m_shape->calculateLocalInertia(m_mass, inertia);
    body = new btRigidBody(m_mass, motionState, m_shape, inertia);
    if (world) {
      world->addRigidBody(body);
    }
  }
}

#endif
