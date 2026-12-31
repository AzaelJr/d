# AzaelJr Debloat — Otimização Windows 11

![Fundo circuito vermelho/roxo](fundo-circuito-vermelho-roxo.jpg)

Otimização conservadora do Windows 11, no padrão Azael Jr: vermelho/preto sobre circuito.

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

## Como usar
PowerShell como administrador:

```powershell
irm "https://raw.githubusercontent.com/AzaelJr/azaeljr-debloat/main/AzaelJr-Debloat.ps1" | iex
```

Simular sem aplicar nada:

```powershell
& ([scriptblock]::Create((irm "https://raw.githubusercontent.com/AzaelJr/azaeljr-debloat/main/AzaelJr-Debloat.ps1"))) -WhatIf
```

Ou baixe `AzaelJr-Debloat.ps1`, botão direito, Executar com PowerShell como administrador.

Reinicie no fim.

## Repositório
`AzaelJr/azaeljr-debloat` — crie o repositório público com esse nome e suba estes arquivos para o comando acima funcionar.
