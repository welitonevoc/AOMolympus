#!/usr/bin/env python3
"""Gera animations/atacar.glb para o Colossus Zeus.

Reutiliza a estrutura de nos (69 nos), skin e recursos do modelo base e
adiciona uma animacao "atacar" que fecha os dedos (falanges 01/02/03 de cada
mao) rotacionando-as em torno do eixo Z local.

Tracks: 30 canais de rotacao (15 nos mao esquerda + 15 nos mao direita).
Duracao: 0.5s (2 keyframes por track).
"""
import copy
import math
import struct

from pygltflib import (
    GLTF2, Accessor, Animation, AnimationChannel, AnimationChannelTarget,
    AnimationSampler, Buffer, BufferView,
)

BASE = "models/civilizations/greek/colossus_zeus/colossus_zeus_base.glb"
OUT = "models/civilizations/greek/colossus_zeus/animations/atacar.glb"

# Nos das falanges (exclui a propria mao e os leafs).
FINGER_L = [14, 15, 16, 18, 19, 20, 22, 23, 24, 26, 27, 28, 30, 31, 32]
FINGER_R = [38, 39, 40, 42, 43, 44, 46, 47, 48, 50, 51, 52, 54, 55, 56]
FINGERS = FINGER_L + FINGER_R  # 30 nos

DURATION = 0.5
ANGLE_Z = -0.7  # radianos: fecha os dedos em direcao a palma (eixo Z)


def quat_from_axis_angle(axis, angle):
    ax, ay, az = axis
    h = angle / 2.0
    s = math.sin(h)
    return (ax * s, ay * s, az * s, math.cos(h))


def main():
    gltf = GLTF2().load(BASE)

    new = GLTF2()
    new.asset = gltf.asset
    new.scene = gltf.scene
    new.scenes = copy.deepcopy(gltf.scenes)
    new.nodes = copy.deepcopy(gltf.nodes)
    new.meshes = copy.deepcopy(gltf.meshes)
    new.materials = copy.deepcopy(gltf.materials) if gltf.materials else None
    new.textures = copy.deepcopy(gltf.textures) if gltf.textures else None
    new.images = copy.deepcopy(gltf.images) if gltf.images else None
    new.samplers = copy.deepcopy(gltf.samplers) if gltf.samplers else None
    new.skins = copy.deepcopy(gltf.skins) if gltf.skins else None

    # Accessors / bufferViews existentes sao copiados; buffer 0 sera recriado.
    new.accessors = copy.deepcopy(gltf.accessors) if gltf.accessors else []
    new.bufferViews = copy.deepcopy(gltf.bufferViews) if gltf.bufferViews else []

    blob = bytearray()
    bv_index = len(new.bufferViews)
    acc_index = len(new.accessors)

    closed = quat_from_axis_angle((0.0, 0.0, 1.0), ANGLE_Z)
    identity = (0.0, 0.0, 0.0, 1.0)

    samplers = []
    channels = []

    for i, node_idx in enumerate(FINGERS):
        # --- input (tempo): 2 scalares ---
        input_offset = len(blob)
        blob += struct.pack("<ff", 0.0, DURATION)
        bv_in = BufferView(
            buffer=0, byteOffset=input_offset, byteLength=8, byteStride=4
        )
        new.bufferViews.append(bv_in)
        acc_in = Accessor(
            bufferView=bv_index,
            byteOffset=0,
            componentType=5126,
            count=2,
            type="SCALAR",
            min=[0.0],
            max=[DURATION],
        )
        new.accessors.append(acc_in)
        acc_in_idx = acc_index
        acc_index += 1
        bv_index += 1

        # --- output (rotacao): 2 vec4 ---
        output_offset = len(blob)
        blob += struct.pack("<ffff", *identity)
        blob += struct.pack("<ffff", *closed)
        bv_out = BufferView(
            buffer=0, byteOffset=output_offset, byteLength=32, byteStride=16
        )
        new.bufferViews.append(bv_out)
        acc_out = Accessor(
            bufferView=bv_index,
            byteOffset=0,
            componentType=5126,
            count=2,
            type="VEC4",
        )
        new.accessors.append(acc_out)
        acc_out_idx = acc_index
        acc_index += 1
        bv_index += 1

        sampler = AnimationSampler(
            input=acc_in_idx,
            output=acc_out_idx,
            interpolation="LINEAR",
        )
        sampler_idx = len(samplers)
        samplers.append(sampler)
        channels.append(
            AnimationChannel(
                sampler=sampler_idx,
                target=AnimationChannelTarget(node=node_idx, path="rotation"),
            )
        )

    # Buffer 0 com todos os dados binarios (accessors existentes do base
    # nao tem dados aqui, mas como nao copiamos seus bufferViews/buffers,
    # esse GLB so contem as novas tracks; os nos/estrutura vem do base).
    new.buffers = [Buffer(byteLength=len(blob))]
    new.set_binary_blob(bytes(blob))

    anim = Animation(name="atacar", samplers=samplers, channels=channels)
    new.animations = [anim]

    new.save(OUT)
    print(f"Gerado {OUT} com {len(channels)} tracks de rotacao (dedos).")


if __name__ == "__main__":
    main()
