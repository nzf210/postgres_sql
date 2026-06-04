# Shared Postgres Database

Proyek ini menyediakan database PostgreSQL dan pgAdmin yang berjalan di atas Docker.
Ini dirancang sebagai database pusat yang bisa diakses oleh banyak proyek Anda yang lain di mesin yang sama (local development).

## Fitur
- PostgreSQL 15 (Alpine)
- pgAdmin 4 untuk antarmuka web manajemen database
- Redis 7 (Alpine) untuk caching dan message broker
- External Docker Network (`shared-db-network`) agar proyek lain bisa berkomunikasi dengan database ini
- Persistent volume (`postgres-data` & `redis-data`) agar data tidak hilang saat container restart

## Cara Menjalankan

1. Sesuaikan kredensial di file `.env` jika diperlukan.
2. Jalankan docker compose:
   ```bash
   docker compose up -d
   ```

## Cara Akses dari Proyek Lain (Lokal)

Jika proyek Anda juga berjalan menggunakan Docker Compose, hubungkan proyek tersebut ke network `shared-db-network`.

Contoh `docker-compose.yml` di proyek lain:

```yaml
version: '3.8'

services:
  web:
    image: your-app-image
    environment:
      - DATABASE_URL=postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
      - REDIS_URL=redis://redis:6379/0
    networks:
      - shared-db-network
      - default

networks:
  shared-db-network:
    external: true
```

## Akses Tools

- **Database (dari Host)**: `localhost:5432` (kredensial sesuai `.env`)
- **Redis (dari Host)**: `localhost:6379`
- **pgAdmin**: `http://localhost:5050`
  - Login default (bisa diubah di `.env`):
    - Email: `admin@local.dev`
    - Password: `adminpassword`
  - Untuk connect db di dalam pgAdmin:
    - Host name / address: `db`
    - Port: `5432`
    - Maintenance database: `postgres`
    - Username & Password: (sesuai `.env`)

## Manajemen Database

Tersedia script `manage-db.sh` untuk memudahkan pembuatan dan penghapusan database proyek baru.

```bash
# Bikin database dan user baru
./manage-db.sh create nama_db nama_user password_user

# Hapus database dan user
./manage-db.sh drop nama_db nama_user
```
# postgres_sql
