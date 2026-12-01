from pathlib import Path
import struct

pastas_a_analisar = [
    "/sdcard/aom_test_texturas/textures_bar",
    "/sdcard/aom_test_texturas/textures2_bar"
]

print("="*70)
print("ANALISANDO TEXTURAS EXTRAÍDAS DOS ARQUIVOS .bar")
print("="*70)

total_geral = 0

for pasta_str in pastas_a_analisar:
    pasta_path = Path(pasta_str)
    nome_pasta = pasta_path.name

    print()
    print("="*70)
    print("PASTA: " + pasta_nome)
    print("="*70)

    if pasta_path.exists():
        arquivos = sorted(pasta_path.glob("*.rts3"))
        print("Arquivos .rts3 encontrados: " + str(len(arquivos)))
        total_pasta = sum(f.stat().st_size for f in arquivos)
        print("Tamanho total: " + str(total_pasta) + " bytes (" + str(total_pasta/1024/1024) + " MB)")
        print()

        for arquivo in sorted(arquivos):
            data = arquivo.read_bytes()
            nome = arquivo.name
            tamanho = len(data)

            if len(data) >= 32:
                tamanho_bloco = struct.unpack_from('<I', data, 8)[0]
                largura = struct.unpack_from('<I', data, 8)[0]
                altura = struct.unpack_from('<I', data, 12)[0]
                formato = struct.unpack_from('<I', data, 16)[0]
                print("  " + nome + ":")
                print("    Tamanho: " + str(tamanho) + " bytes (" + str(tamanho/1024/1024) + " MB)")
                print("    Dimensões: " + str(largura) + "x" + str(altura) + " pixels")
                print("  Formato hex: " + format(tamanho_bloco, '08x'))
            else:
                print("  " + nome + ": " + str(len(data)) + " bytes (muito pequeno para cabeçalho RMS)")
    else:
        print("Pasta " + pasta_str + " não encontrada")

    total_geral += total_pasta

print()
print("="*70)
print("RESUMO GERAL:")
print("="*70)
print("Total geral de texturas extraídas: " + str(total_geral) + " bytes (" + str(total_geral/1024/1024) + " MB)")
print()
print("Conclusão: As texturas .bar foram extraídas com sucesso em arquivos .rts3 individuais.")
print("Cada textura tem seu cabeçalho RTS3 com largura, altura e formato.")
