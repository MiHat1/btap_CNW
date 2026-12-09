# Hướng dẫn Deploy EnglishHub (`btap_CNW`) lên AWS EC2 bằng Docker & Nginx Load Balancer

## Kiến trúc triển khai
```text
Internet (HTTPS 443 / HTTP 80)
        │
        ▼
[ AWS EC2 Security Group ] (Chỉ mở 80, 443 và 22 theo IP quản trị)
        │
        ▼
[ Nginx Load Balancer Container ] (Rate Limit + Security Headers + Gzip + ip_hash)
       / \
      ▼   ▼
 [app1]   [app2]   (2 Tomcat 9.0 Containers chạy ROOT.war EnglishHub + HikariCP Pool)
       \ /
        ▼ (Mạng nội bộ backend_net - KHÔNG mở port 3306 ra ngoài)
[ MySQL 8.4 Container ] (Docker Volume mysql_data + database/init.sql)
```

---

## Bước 1: Tạo file `.env` và kiểm tra cấu hình Docker

Trong thư mục gốc `btap_CNW`, các file Docker đã được cấu hình sẵn:
- `Dockerfile`: Multi-stage build với `tomcat:9.0-jdk17-temurin` (biên dịch `src/main/java` bằng `javac --release 17`, đóng gói `ROOT.war`, chạy dưới user non-root `tomcat`).
- `docker-compose.yml`: Khởi chạy `mysql` (`mysql:8.4`), `app1`, `app2`, và `nginx` (`nginx:1.27-alpine`).
- `nginx/nginx.conf`: Cân bằng tải `ip_hash`, giới hạn request cho `/login`, `/register`, cache `/assets/`, proxy `/health`.

Tạo file `.env` từ `.env.example`:
```bash
cp .env.example .env
```

Mở `.env` và **thay đổi mật khẩu mạnh** trước khi deploy:
```env
MYSQL_ROOT_PASSWORD=MatKhauRootManh_2026!
MYSQL_DATABASE=english_hub
MYSQL_USER=englishhub_app
MYSQL_PASSWORD=MatKhauAppManh_2026!

# HikariCP Connection Pool Tuning
DB_POOL_MAX_SIZE=20
DB_POOL_MIN_IDLE=5
DB_POOL_TIMEOUT_MS=30000
DB_POOL_IDLE_TIMEOUT_MS=600000
DB_POOL_MAX_LIFETIME_MS=1800000
```

> **Lưu ý:** Không commit file `.env` lên Git (file `.dockerignore` đã loại trừ `.env` khỏi build context).

---

## Bước 2: Kiểm tra & Build thử Docker / Docker Compose (tùy chọn tại local)

Nếu máy cá nhân có cài Docker Desktop, bạn có thể kiểm tra cấu hình và build thử trước khi đưa lên EC2:
```bash
# Kiểm tra cú pháp docker-compose.yml với file .env
docker compose config -q

# Build image và chạy thử toàn bộ hệ thống
docker compose up -d --build

# Kiểm tra trạng thái healthy của mysql, app1, app2, nginx
docker compose ps

# Kiểm tra endpoint /health qua Nginx
curl -I http://localhost/health
```
Sau khi test xong tại local, dừng container nếu cần: `docker compose down`.

---

## Bước 3: Khởi tạo và cấu hình máy chủ AWS EC2

1. Đăng nhập **AWS Console** -> chọn dịch vụ **EC2** -> nhấn **Launch instance**.
2. **Name**: `english-hub-prod`.
3. **AMI**: Chọn **Ubuntu Server 24.04 LTS (HVM)**.
4. **Instance type**:
   - Khuyến nghị `t3.small` (2 vCPU, 2GB RAM) hoặc `t3.medium` (4GB RAM) để chạy mượt MySQL 8.4 + 2 node Tomcat + Nginx.
   - Nếu dùng Free Tier `t2.micro` / `t3.micro` (1GB RAM), **bắt buộc** tạo thêm 2GB Swap ở Bước 4 để tránh tràn RAM khi build/chạy.
5. **Key pair**: Tạo mới cặp khóa `.pem` (ví dụ `englishhub-key.pem`) và tải về máy.
6. **Network settings (Security Group - Rất quan trọng về bảo mật)**:
   - `SSH (22)`: Chọn **My IP** (không để `0.0.0.0/0`).
   - `HTTP (80)`: `0.0.0.0/0` (để người dùng truy cập và Certbot xác thực SSL).
   - `HTTPS (443)`: `0.0.0.0/0`.
   - **Tuyệt đối KHÔNG mở** port `3306` (MySQL) hay `8080` (Tomcat) ra Internet.
7. **Storage**: Chọn tối thiểu `20 GB gp3`. Nhấn **Launch instance**.

---

## Bước 4: Kết nối SSH và cài đặt Docker trên EC2

Trên máy cá nhân, SSH vào EC2:
```bash
chmod 400 englishhub-key.pem
ssh -i englishhub-key.pem ubuntu@<PUBLIC_IP_CUA_EC2>
```

Trên EC2, cập nhật hệ điều hành và cài đặt **Docker + Docker Compose Plugin**:
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y ca-certificates curl gnupg unzip git

sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Cho phép user ubuntu chạy docker không cần sudo
sudo usermod -aG docker $USER
newgrp docker
```

*(Nếu dùng EC2 1GB RAM `t2.micro` / `t3.micro`, tạo thêm 2GB Swap)*:
```bash
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

---

## Bước 5: Đưa mã nguồn lên EC2, cấu hình `.env` và Deploy

### 5.1. Đưa mã nguồn lên EC2
- **Cách 1 (khuyên dùng):** Push `btap_CNW` lên GitHub rồi clone trên EC2:
  ```bash
  git clone <URL_REPO_CUA_BAN> btap_CNW
  cd btap_CNW
  ```
- **Cách 2:** Nén `btap_CNW` thành `btap_CNW.zip` trên máy cá nhân và copy lên EC2 bằng `scp`:
  ```bash
  scp -i englishhub-key.pem btap_CNW.zip ubuntu@<PUBLIC_IP_CUA_EC2>:~/
  ```
  Sau đó giải nén trên EC2:
  ```bash
  unzip btap_CNW.zip -d btap_CNW
  cd btap_CNW
  ```

### 5.2. Tạo file `.env` trên EC2
```bash
cp .env.example .env
nano .env
```
*(Chỉnh `MYSQL_ROOT_PASSWORD` và `MYSQL_PASSWORD` thành mật khẩu mạnh, lưu bằng `Ctrl+O` -> `Enter` -> `Ctrl+X`).*

### 5.3. Build và khởi chạy hệ thống
```bash
# Build image WAR + Tomcat 9.0 và khởi động MySQL + 2 node Tomcat + Nginx
docker compose up -d --build

# Kiểm tra trạng thái các container (chờ mysql healthy và app1/app2 healthy)
docker compose ps

# Xem log khởi động nếu cần kiểm tra lỗi
docker compose logs -f mysql app1 app2 nginx
```

### 5.4. Kiểm tra sau deploy
```bash
# Gọi endpoint /health qua Nginx — Header X-Upstream-Node sẽ hiển thị node Tomcat đang xử lý
curl -i http://localhost/health
```

Mở trình duyệt truy cập `http://<PUBLIC_IP_CUA_EC2>` để sử dụng website **EnglishHub**!
- Tài khoản mẫu **Admin**: `admin@englishhub.vn` / `Admin@123`
- Tài khoản mẫu **Học viên**: `hocvien@englishhub.vn` / `Admin@123`

---

## Bước 6: Kích hoạt HTTPS (SSL/TLS) cho Production (khi có tên miền)

Khi đã trỏ tên miền (ví dụ `englishhub.vn`) về `<PUBLIC_IP_CUA_EC2>`:
1. Cài Certbot trên host (hoặc dùng **AWS Application Load Balancer + ACM** đứng trước EC2).
2. Nếu dùng Certbot với container Nginx, dừng tạm `nginx` để cấp chứng chỉ:
   ```bash
   sudo apt install -y certbot
   docker compose stop nginx
   sudo certbot certonly --standalone -d englishhub.vn -d www.englishhub.vn
   ```
3. Mount `/etc/letsencrypt:/etc/letsencrypt:ro` vào service `nginx` trong `docker-compose.yml` và bỏ comment block `listen 443 ssl http2;` trong `nginx/nginx.conf`.
4. Bật `<secure>true</secure>` trong `src/main/webapp/WEB-INF/web.xml` để cookie session chỉ truyền qua HTTPS, rồi build lại `app1` và `app2`.
5. Khởi động lại Nginx: `docker compose up -d nginx`.

---

## Bước 7: Backup Database & Cập nhật code không gián đoạn

```bash
# Sao lưu database định kỳ (nạp biến từ .env trước khi chạy)
set -a && source .env && set +a
docker exec englishhub-mysql mysqldump -u root -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE" > backup_$(date +%F).sql

# Cập nhật code mới không gián đoạn (Rolling restart từng node)
git pull
docker compose build app1 app2
docker compose up -d --no-deps app1
sleep 15
docker compose up -d --no-deps app2
```
