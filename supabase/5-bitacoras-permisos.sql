-- =============================================================
--  Permisos de la carpeta de bitácoras: incluir a la líder
--  Ejecutar en SQL Editor (una vez) en cada proyecto.
--
--  Antes, la regla solo permitía ver los archivos de los colegios
--  asignados a la persona. La líder del proyecto no está asignada
--  a colegios, así que no podía abrir ni descargar nada.
-- =============================================================

drop policy if exists "bitacoras leer" on storage.objects;
create policy "bitacoras leer" on storage.objects for select to authenticated
  using (bucket_id = 'bitacoras'
         and (public.es_lider()
              or (storage.foldername(name))[1] in (select public.mis_colegios())));

drop policy if exists "bitacoras subir" on storage.objects;
create policy "bitacoras subir" on storage.objects for insert to authenticated
  with check (bucket_id = 'bitacoras'
         and (public.es_lider()
              or (storage.foldername(name))[1] in (select public.mis_colegios())));

drop policy if exists "bitacoras borrar" on storage.objects;
create policy "bitacoras borrar" on storage.objects for delete to authenticated
  using (bucket_id = 'bitacoras'
         and (public.es_lider()
              or (storage.foldername(name))[1] in (select public.mis_colegios())));
