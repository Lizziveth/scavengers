-- 28. La Crónica se publica sola cada madrugada: 9:00 en hora universal, 4:00 en Bogotá
create extension if not exists pg_cron with schema pg_catalog;
select cron.schedule('cronica', '0 9 * * *', 'select public.publica_cambios()');
