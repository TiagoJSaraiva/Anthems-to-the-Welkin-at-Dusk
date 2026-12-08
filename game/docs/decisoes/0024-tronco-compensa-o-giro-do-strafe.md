# 0024 — Tronco compensa o giro do quadril ao correr de lado

- **Data**: 2026-12
- **Status**: aceita

## Contexto
Na cautela (e com o escudo do player erguido) o corpo fica virado para o alvo e anda de lado, com
os clipes `Running_Strafe_Left/Right` do KayKit, os únicos de lado no pacote. Esses clipes giram o
osso raiz 60° para onde o personagem anda; o tronco do próprio clipe desfaz só parte disso, e a
camada de cima (decisão 0018) ainda troca o tronco pela pose da guarda. O personagem todo parecia
olhar para onde andava, não para o alvo.

## Decisão
- Um `UpperBodyTwist` (`SkeletonModifier3D`) gira o osso `upper_body_root` ao contrário do giro
  vertical do pai dele (o quadril) em relação ao repouso. As pernas seguem na diagonal do clipe; o
  tronco, os braços e a cabeça ficam de frente, com a pose da guarda intacta.
- O `CharacterAnimator` cria um em cada `Skeleton3D` no `_ready` (como a `AnimationTree`) e usa o
  peso da camada de cima como `influence`: a compensação só vale com a guarda erguida.
- A conta fica em regras puras (`BodyTwistRules`).

## Alternativas descartadas
- **`LookAtModifier3D` apontando o tronco para a frente**: reescreve a direção do osso inteira e
  apaga o giro de 15° que a pose da guarda tem.
- **Tirar a trilha de giro da raiz dos clipes**: o personagem correria para a frente enquanto
  desliza de lado.

## Consequências
Qualquer personagem com `CharacterAnimator` ganha a compensação sem mexer na cena. A pose com os
modifiers só existe no momento do `Skeleton3D.skeleton_updated`; depois o esqueleto volta à pose
da animação, e é nesse sinal que um teste deve medir.
