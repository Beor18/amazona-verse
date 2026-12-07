"""Convierte los modelos originales de Amazona Verse para el importador 3D de Roblox.

Uso desde la raíz del repo, con Blender 4.x instalado:
  blender --background --python roblox/tools/convert_models.py

No modifica los GLB de origen ni crea sustitutos. Los FBX y texturas generados se
guardan en roblox/assets/imports/, carpeta ignorada por git.
"""

from __future__ import annotations

import argparse
from pathlib import Path
import sys

import bpy


REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUTPUT = REPO_ROOT / "roblox" / "assets" / "imports"
MODELS = {
    "Vittata": REPO_ROOT / "assets" / "models" / "vittata_base_lod1.glb",
    "Chispa": REPO_ROOT / "assets" / "models" / "personajes" / "chispa.glb",
}


def parse_args() -> argparse.Namespace:
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--vittata", type=Path, default=MODELS["Vittata"])
    parser.add_argument("--chispa", type=Path, default=MODELS["Chispa"])
    return parser.parse_args(argv)


def convert(source: Path, destination: Path) -> None:
    if not source.is_file():
        raise FileNotFoundError(f"No existe el modelo original: {source}")

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))

    model_objects = [
        obj for obj in bpy.context.scene.objects if obj.type in {"MESH", "ARMATURE", "EMPTY"}
    ]
    if not any(obj.type == "MESH" for obj in model_objects):
        raise RuntimeError(f"El modelo no contiene mallas: {source}")

    for obj in bpy.context.scene.objects:
        obj.select_set(False)
    for obj in model_objects:
        obj.select_set(True)

    armatures = [obj for obj in model_objects if obj.type == "ARMATURE"]
    meshes = [obj for obj in model_objects if obj.type == "MESH"]
    if not armatures:
        print(
            f"AVISO: {source.name} no trae armadura. Se conserva como modelo visual; "
            "no se inventa ni se deforma su geometría."
        )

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
        bake_anim_use_all_actions=False,
        path_mode="COPY",
    )
    print(
        f"OK: {source.name} -> {destination.name}; "
        f"{len(meshes)} mallas, {len(armatures)} armaduras. Origen intacto."
    )


def main() -> None:
    args = parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    sources = {"Vittata": args.vittata.resolve(), "Chispa": args.chispa.resolve()}
    for name, source in sources.items():
        convert(source, output / f"{name}.fbx")
    print(f"Conversión terminada. Importa los FBX desde Studio: {output}")


if __name__ == "__main__":
    main()
