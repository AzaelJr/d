# AzaelJr Debloat — Otimização Windows 11

Otimização conservadora do Windows 11, no padrão Azael Jr.

**Pensou em formatar? Não formata. Chama o Azael Jr.**

## O que faz
- Ponto de restauração antes de mexer
- Energia em desempenho máximo, hibernação desligada
- Efeitos visuais em desempenho, transparência fora, tema escuro e destaque vermelho
- Sugestões, anúncios e telemetria desligados
- Widgets fora, pesquisa limpa, apps em segundo plano desligados
- Remove bloatware comum (notícias, clima, Solitaire, Clipchamp, Teams pessoal, Spotify etc.)
- Limpa temporários e desativa 4 serviços seguros

Não mexe em registro milagroso nem em serviço crítico. Não desativa Windows Update nem Defender.

### Exemplo

![AzaelJr Debloat em execução](exemplo.jpg)

## Como usar
PowerShell como administrador:

```powershell
irm https://azaeljr.github.io/AJ/d.ps1|iex
```

Simular sem aplicar nada:

```powershell
& ([scriptblock]::Create((irm "https://raw.githubusercontent.com/AzaelJr/AJ/main/d.ps1"))) -WhatIf
```

Ou baixe `d.ps1`, botão direito, Executar com PowerShell como administrador.

Reinicie no fim.

## Repositório
`AzaelJr/AJ`
