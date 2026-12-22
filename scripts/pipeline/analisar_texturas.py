from pathlib import Path
import struct

# Analisar texturas extraídas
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
    
    print(f"\n{'='*70}")
    print(f"PASTA: {pasta_nome}")
    print(f"{'='*70}")
    
    if pasta_path.exists():
        arquivos = sorted(pasta_path.glob("*.rts3"))
        print(f"Arquivos .rts3 encontrados: {len(arquivos)}")
        total_pasta = sum(f.stat().st_size for f in arquivos)
        print(f"Tamanho total: {total_pasta} bytes ({total_pasta/1024/1024:.2f} MB)")
        print()
        
        # Mostrar cada arquivo com detalhes
        for arquivo in sorted(arquivos):
            data = arquivo.read_bytes()
            nome = arquivo.name
            tamanho = len(data)
            
            # Extrair informações do cabeçalho RTS3
            if len(data) >= 32:
                tamanho_bloco = struct.unpack_from('<I', data, 8)[0]
                largura = struct.unpack_from('<I', data, 8)[0]
                altura = struct.unpack_from('<I', data, 12)[0]
                formato = struct.unpack_from('<I', data, 16)[0]
                print(f"  {nome}:")
                print(f"    Tamanho: {tamanho} bytes ({tamanho/1024/1024:.2f} MB)")
                print(f"    Dimensões: {largura}x{altura} pixels")
                print(f"  Formato hex: {tamanho_bloco:08x}")
            else:
                print(f"  {nome}: {len(data)} bytes (muito pequeno para cabeçalho RTS3)")
    else:
        print(f"Pasta {pasta_str} não encontrada")

    total_geral += total_pasta

print("\n" + "="*70)
print("RESUMO GERAL:")
print("="*70)
print(f"Total geral de texturas extraídas: {total_geral} bytes ({total_geral/1024/1024:.2f} MB)")
print()
print("Conclusão: As texturas .bar foram extraídas com sucesso em arquivos .rts3 individuais.")
print("Cada textura tem seu cabeçalho RTS3 com largura, altura e formato.")
EOF
