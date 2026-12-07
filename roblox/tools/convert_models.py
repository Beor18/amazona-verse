"""Convierte y valida los modelos originales para el importador 3D de Roblox.

Uso desde la raíz del repo, con Blender 4.x instalado:
  blender --background --python roblox/tools/convert_models.py

No modifica los GLB de origen ni crea sustitutos. Los FBX y sus texturas relativas
se guardan en roblox/assets/imports/, carpeta ignorada por git.
"""

from __future__ import annotations

import argparse
from pathlib import Path
import sys

import bpy


REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUTPUT = REPO_ROOT / "roblox" / "assets" / "imports"
MODELS = {
    "Vittata": REPO_ROOT / "assets" / "models" / "vittata.glb",
    "Tuerca": REPO_ROOT / "assets" / "models" / "personajes" / "tuerca.glb",
}


def parse_args() -> argparse.Namespace:
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--vittata", type=Path, default=MODELS["Vittata"])
    parser.add_argument("--tuerca", type=Path, default=MODELS["Tuerca"])
    return parser.parse_args(argv)


def make_texture_paths_portable(destination: Path, texture_paths: list[Path]) -> None:
    """Sustituye Filename absoluto sin cambiar las longitudes del FBX binario."""
    data = destination.read_bytes()
    for texture_path in texture_paths:
        absolute = str(texture_path).encode("utf-8")
        relative = texture_path.relative_to(destination.parent).as_posix().encode("utf-8")
        padding = len(absolute) - len(relative)
        if padding < 2:
            raise RuntimeError(f"No se puede hacer portable la ruta: {texture_path}")
        if padding % 2:
            prefix = b".//" + b"./" * ((padding - 3) // 2)
        else:
            prefix = b"./" * (padding // 2)
        replacement = prefix + relative
        if len(replacement) != len(absolute):
            raise RuntimeError(f"No se pudo conservar la longitud FBX: {texture_path}")
        data = data.replace(absolute, replacement)
    destination.write_bytes(data)


def validate_roundtrip(
    destination: Path,
    expected_vertices: int,
    expected_polygons: int,
    expected_armatures: int,
    expected_animations: int,
    expected_textures: int,
) -> None:
    """Reimporta el FBX en limpio para detectar exportaciones vacías o incompletas."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(destination))
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    armatures = [obj for obj in bpy.context.scene.objects if obj.type == "ARMATURE"]
    vertices = sum(
        len({vertex for polygon in obj.data.polygons for vertex in polygon.vertices}) for obj in meshes
    )
    polygons = sum(len(obj.data.polygons) for obj in meshes)
    animations = len(bpy.data.actions)
    loaded_textures = sum(1 for image in bpy.data.images if image.source == "FILE" and image.size[0] > 0)

    if not destination.is_file() or destination.stat().st_size == 0:
        raise RuntimeError(f"FBX ausente o vacío: {destination}")
    if vertices != expected_vertices:
        raise RuntimeError(f"{destination.name}: vértices {vertices} != {expected_vertices}")
    if len(armatures) != expected_armatures:
        raise RuntimeError(f"{destination.name}: armaduras {len(armatures)} != {expected_armatures}")
    if polygons != expected_polygons:
        raise RuntimeError(f"{destination.name}: polígonos {polygons} != {expected_polygons}")
    if expected_animations and animations == 0:
        raise RuntimeError(f"{destination.name}: se perdieron todas las animaciones")
    if expected_textures and loaded_textures < expected_textures:
        raise RuntimeError(f"{destination.name}: texturas legibles {loaded_textures} < {expected_textures}")
    print(
        f"VALIDADO: {destination.name}; {len(meshes)} mallas, {vertices} vértices usados, "
        f"{polygons} polígonos, {len(armatures)} armaduras, {animations} acciones, "
        f"{loaded_textures} texturas legibles."
    )


def convert(source: Path, destination: Path) -> None:
    if not source.is_file():
        raise FileNotFoundError(f"No existe el modelo original: {source}")

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))

    model_objects = [
        obj
        for obj in bpy.context.scene.objects
        if obj.type in {"MESH", "ARMATURE", "EMPTY"}
        and not any(collection.name == "glTF_not_exported" for collection in obj.users_collection)
    ]
    meshes = [obj for obj in model_objects if obj.type == "MESH"]
    armatures = [obj for obj in model_objects if obj.type == "ARMATURE"]
    if not meshes:
        raise RuntimeError(f"El modelo no contiene mallas: {source}")
    if not armatures:
        print(
            f"AVISO: {source.name} no trae armadura. Se conserva como modelo visual; "
            "no se inventa ni se deforma su geometría."
        )

    for obj in bpy.context.scene.objects:
        obj.select_set(False)
    for obj in model_objects:
        obj.select_set(True)

    vertices = sum(
        len({vertex for polygon in obj.data.polygons for vertex in polygon.vertices}) for obj in meshes
    )
    polygons = sum(len(obj.data.polygons) for obj in meshes)
    animations = len(bpy.data.actions)
    textures = sum(
        1
        for image in bpy.data.images
        if image.source == "FILE" and (image.packed_file or image.size[0] > 0)
    )
    if textures:
        texture_paths = []
        texture_dir = destination.parent / f"{destination.stem}_textures"
        texture_dir.mkdir(parents=True, exist_ok=True)
        for index, image in enumerate(bpy.data.images):
            if image.source != "FILE" or not (image.packed_file or image.size[0] > 0):
                continue
            safe_name = "".join(
                character if character.isalnum() or character in "-_" else "_" for character in image.name
            )
            if image.packed_file:
                data = image.packed_file.data
                extension = ".png" if data.startswith(b"\x89PNG") else ".jpg"
                texture_path = texture_dir / f"{index:02d}_{safe_name}{extension}"
                texture_path.write_bytes(data)
            else:
                image.file_format = "PNG"
                texture_path = texture_dir / f"{index:02d}_{safe_name}.png"
                image.filepath = str(texture_path)
                image.save()
            portable_image = bpy.data.images.load(str(texture_path), check_existing=False)
            texture_paths.append(texture_path)
            portable_image.pack()
            for material in bpy.data.materials:
                if not material.use_nodes:
                    continue
                for node in material.node_tree.nodes:
                    if node.type == "TEX_IMAGE" and node.image == image:
                        node.image = portable_image
    bpy.ops.file.pack_all()
    bpy.ops.export_scene.fbx(
        filepath=str(destination),
        use_selection=True,
        object_types={"MESH", "ARMATURE", "EMPTY"},
        apply_unit_scale=True,
        apply_scale_options="FBX_SCALE_NONE",
        axis_forward="-Z",
        axis_up="Y",
        add_leaf_bones=False,
        use_armature_deform_only=False,
        bake_anim=True,
        bake_anim_use_all_bones=True,
        bake_anim_use_all_actions=True,
        path_mode="RELATIVE",
        embed_textures=False,
    )
    print(
        f"OK: {source.name} -> {destination.name}; {len(meshes)} mallas, "
        f"{len(armatures)} armaduras, {animations} acciones. Origen intacto."
    )
    if textures:
        make_texture_paths_portable(destination, texture_paths)
    validate_roundtrip(destination, vertices, polygons, len(armatures), animations, textures)


def main() -> None:
    args = parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    sources = {"Vittata": args.vittata.resolve(), "Tuerca": args.tuerca.resolve()}
    for name, source in sources.items():
        convert(source, output / f"{name}.fbx")
    print(f"Conversión y reimportación terminadas. FBX para Studio: {output}")


if __name__ == "__main__":
    main()
