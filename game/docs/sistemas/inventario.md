# Inventário

## Propósito
Protótipo da tela de inventário: lista vertical de itens à esquerda e, à direita, o item
selecionado em 3D, girando, com o nome e a descrição. Os itens são só de ver, sem uso.

## Componentes
- `inventory/item_data.gd` (`ItemData`, Resource): `display_name`, `description` e `preview_scene` (o modelo da prévia). Um `.tres` por item.
- `inventory/item_preview_rules.gd` (`ItemPreviewRules`): regras puras do enquadramento (escala pelo maior lado, centro na origem).
- `inventory/items/`: os três itens provisórios: `worn_sword.tres` (espada do KayKit), `broken_arrow.tres` (flecha do KayKit) e `hymnal.tres` (livro feito de caixas, `hymnal.tscn`). Textos em inglês.
- `ui/inventory/inventory_menu.tscn` + `ui/inventory/inventory_menu.gd` (`InventoryMenu`, CanvasLayer na camada 20, `process_mode` Always): `%ItemList` à esquerda; à direita, um `SubViewport` com mundo próprio (câmera, luz, fundo transparente e o `%Pivot` onde o modelo fica), `%ItemName` e `%ItemDescription`. Instanciado na `LevelSequence`.

## Regras
- I (`inventory`) abre, pela `LevelSequence`, nas mesmas condições da pausa (nenhum menu aberto, fora da troca de fase e da morte). Aberto, pausa a árvore; I ou Esc fecham e retomam.
- Ao abrir, o primeiro item fica selecionado e a lista recebe o foco (setas trocam o item).
- Prévia: o modelo é escalado para o maior lado medir `preview_size` (1,6 m), centrado no pivô e girado a `spin_speed` (0,8 rad/s); trocar de item recomeça o giro.
- A lista de itens é o `@export items` do `InventoryMenu`; o inventário não muda durante o jogo e não entra no save.

## Sinais
- `ItemList.item_selected` → `InventoryMenu._on_item_list_item_selected`.

## Testes
- `test/unit/item_preview_rules_test.gd`: escala pelo maior lado, caixa vazia, centro na origem.
- `test/scenes/inventory_menu_test.gd`: I abre e pausa com o primeiro item, selecionar troca nome e modelo, I fecha e retoma.
