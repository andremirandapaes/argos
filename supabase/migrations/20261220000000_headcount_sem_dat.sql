-- =============================================================================
-- ARGOS — HeadCount: departamento DAT fora da visão
-- Só substitui a view vw_headcount_linhas (mesmas colunas). Tabelas e dados não mudam.
-- =============================================================================
-- Pedido do usuário em 2026-12-20: desconsiderar o departamento DAT (Backoffice).
-- O leitor da exportação (classificarCentro em ler-sistema.ts) já ignora o DAT nas próximas
-- importações; aqui ele sai também das bases já importadas (Nov/26: 12 AM + 4 RR).
-- Resto da regra igual à 20261124000000_headcount_logistica_set25.sql.
-- =============================================================================

create or replace view public.vw_headcount_linhas
with (security_invoker = true) as
with cobertura_sistema as (
  -- mês + UF que têm exportação do sistema
  select f.competencias[1] as competencia, u.uf
    from public.hc_fontes f
         cross join lateral unnest(f.ufs) as u(uf)
   where f.tipo = 'sistema'
)
select l.id, l.competencia, l.uf, l.area, l.distribuidora, l.centro, l.departamento,
       l.cargo, l.vinculo, l.quantidade, l.fonte
  from public.hc_linhas l
  join public.hc_fontes f on f.fonte = l.fonte
 where upper(coalesce(l.departamento, '')) <> 'DAT'
   and (-- sistema: Comercial e Backoffice sempre; Logística de Set/25 em diante
       (f.tipo = 'sistema' and (l.area <> 'Logística' or l.competencia >= date '2025-09-01'))
       -- planilhas: terceirizados, se o mês não tem lançamento no ARGOS
    or (f.tipo <> 'sistema' and l.vinculo = 'Terceirizado'
        and not exists (select 1 from public.hc_terceirizados_mes t where t.competencia = l.competencia))
       -- planilhas: onde não há exportação do sistema no mês + UF (Logística até Ago/25: sempre da planilha)
    or (f.tipo <> 'sistema' and l.vinculo <> 'Terceirizado'
        and ((l.area = 'Logística' and l.competencia < date '2025-09-01')
             or not exists (select 1 from cobertura_sistema c where c.competencia = l.competencia and c.uf = l.uf))))
union all
select -i.id, i.competencia, i.uf, i.area,
       i.distribuidora,
       case when i.area = 'Comercial' then coalesce(i.centro, 'Centro não informado') end,
       i.departamento,
       case when i.area = 'Backoffice' then null else 'Terceirizado (cargo não informado)' end,
       'Terceirizado', i.quantidade, 'lancamento_terceirizados'
  from public.hc_terceirizados_itens i
 where upper(coalesce(i.departamento, '')) <> 'DAT';
