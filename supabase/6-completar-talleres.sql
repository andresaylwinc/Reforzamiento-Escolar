-- =============================================================
--  Completar el taller de las clases antiguas
--  Ejecutar en SQL Editor, en el proyecto "reforzamiento-escolar".
--
--  Las clases registradas antes del cambio tienen el taller vacío.
--  Este script intenta deducirlo del nombre del curso o del colegio
--  (por ejemplo "9.1", "10.2"). Las que no se puedan deducir quedan
--  vacías y se listan al final para completarlas a mano.
-- =============================================================

-- 1) Estado actual -------------------------------------------------
select count(*) filter (where taller = '')      as sin_taller,
       count(*) filter (where taller <> '')     as con_taller,
       min(fecha)                               as primera_clase,
       max(fecha)                               as ultima_clase
  from public.clases;

-- 2) Qué colegios y cursos hay (para saber qué nombres usar) -------
select co.nombre                              as colegio,
       coalesce(k.nombre, '(sin curso)')      as curso,
       count(cl.id)                           as clases,
       count(cl.id) filter (where cl.taller = '') as sin_taller
  from public.colegios co
  left join public.cursos  k  on k.colegio_id  = co.id
  left join public.clases  cl on cl.colegio_id = co.id
 group by 1, 2
 order by 1, 2;

-- 3) Relleno desde el nombre del curso ("9.1", "10.2", ...) --------
update public.clases cl
   set taller = k.nombre
  from public.cursos k
 where k.colegio_id = cl.colegio_id
   and (cl.taller = '' or cl.taller is null)
   and k.nombre ~ '^[0-9]{1,2}\.[0-9]$';

-- 4) Relleno desde el nombre del colegio ("... 9.1") ---------------
update public.clases cl
   set taller = (regexp_match(co.nombre, '([0-9]{1,2}\.[0-9])'))[1]
  from public.colegios co
 where co.id = cl.colegio_id
   and (cl.taller = '' or cl.taller is null)
   and co.nombre ~ '[0-9]{1,2}\.[0-9]';

-- 5) Cuántas quedaron sin taller -----------------------------------
select count(*) filter (where taller = '')  as quedan_sin_taller,
       count(*) filter (where taller <> '') as con_taller
  from public.clases;

-- 6) Las que siguen vacías, por colegio ----------------------------
select co.nombre as colegio, count(*) as clases_sin_taller, min(cl.fecha) as desde, max(cl.fecha) as hasta
  from public.clases cl
  join public.colegios co on co.id = cl.colegio_id
 where cl.taller = ''
 group by 1
 order by 1;
