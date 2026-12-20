-- =============================================================================
-- ARGOS — HeadCount: Luzia Natalia Dantas fora da contagem
-- Correção de dados (hc_linhas), sem mudar estrutura.
-- =============================================================================
-- Pedido do usuário em 2026-12-20: retirar LUZIA NATALIA DANTAS (Recepcionista, centro
-- "Depto Pessoal", AM, admitida em 14/01/2026) de todos os meses em que foi contada.
-- A base guarda só a contagem por cargo, então sai 1 Recepcionista do Departamento pessoal AM
-- nos meses em que ela entrou: Abr a Set/26 e Nov/26 (2 → 1). Em Out/26 ela não está na
-- exportação (o Recepcionista já é 1). Jan a Mar/26 o Recepcionista (1) está em Gente & gestão
-- e é a mesma pessoa de 2025, antes da admissão dela.
-- O leitor (EXCLUIR_PESSOAS em ler-sistema.ts) já a ignora nas próximas importações; reimportar
-- um desses meses não a traz de volta.
-- =============================================================================

update public.hc_linhas
   set quantidade = quantidade - 1
 where uf = 'AM'
   and area = 'Backoffice'
   and departamento = 'Departamento pessoal'
   and cargo = 'Recepcionista'
   and quantidade = 2
   and fonte in ('sistema_2026-04', 'sistema_2026-05', 'sistema_2026-06', 'sistema_2026-07',
                 'sistema_2026-08', 'sistema_2026-09', 'sistema_2026-11');
