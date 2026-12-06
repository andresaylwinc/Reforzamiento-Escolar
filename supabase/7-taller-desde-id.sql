-- =============================================================
--  Recuperar el taller de las clases ya registradas
--  Ejecutar en SQL Editor, en el proyecto "reforzamiento-escolar".
--
--  Cada clase se guarda con un identificador con esta forma:
--      s-<colegio>-<taller>-<fecha>      por ejemplo  s-c7-9.1-2026-11-20
--  Aunque el campo "taller" quedó vacío por un error de la app,
--  el taller sí está dentro del identificador. Aquí se recupera.
-- =============================================================

-- 1) Cuántas se pueden recuperar -----------------------------------
select count(*) as recuperables
  from public.clases
 where (taller = '' or taller is null)
   and id ~ '-[0-9]{1,2}\.[0-9]-[0-9]{4}-[0-9]{2}-[0-9]{2}$';

-- 2) Recuperar desde el identificador -------------------------------
update public.clases
   set taller = (regexp_match(id, '-([0-9]{1,2}\.[0-9])-[0-9]{4}-[0-9]{2}-[0-9]{2}$'))[1]
 where (taller = '' or taller is null)
   and id ~ '-[0-9]{1,2}\.[0-9]-[0-9]{4}-[0-9]{2}-[0-9]{2}$';

-- 3) Resultado ------------------------------------------------------
select count(*) filter (where taller = '')  as quedan_sin_taller,
       count(*) filter (where taller <> '') as con_taller
  from public.clases;

-- 4) Revisar si hay clases repetidas de la misma fecha --------------
--    (puede pasar si una clase antigua se volvió a guardar después)
select co.nombre as colegio, cl.fecha, count(*) as filas,
       string_agg(coalesce(nullif(cl.taller,''), '(sin taller)'), ', ') as talleres
  from public.clases cl
  join public.colegios co on co.id = cl.colegio_id
 group by 1, 2
having count(*) > 1
 order by cl.fecha desc;
