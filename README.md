# AmneziaWG on Oracle Cloud Always Free

GitHub хранит код и запускает Terraform; **VPN работает на Oracle VM**, не на GitHub Actions. Это бесплатный облачный вариант с целью 24/7, но без SLA и гарантии доступности ARM capacity.

## Что создаётся
- Ubuntu 24.04 ARM64, 1 OCPU / 6 GB RAM (в пределах Always Free квоты).
- VCN, публичная подсеть, Internet Gateway, публичный IPv4.
- UDP 443 для AmneziaWG, SSH 22.
- Автоустановка AmneziaWG при первом запуске. Профили появятся в `/root/awg/`.

Используется [bivlked/amneziawg-installer](https://github.com/bivlked/amneziawg-installer), поддерживающий ARM64 и AmneziaWG 3.1.

## 1. Oracle Cloud
1. Создайте аккаунт [Oracle Cloud Free Tier](https://www.oracle.com/cloud/free/).
2. В Console найдите OCID tenancy и home region.
3. Создайте пользователя с API signing key и правами управления Compute/Networking в нужном compartment.
4. Сохраните приватный PEM API key, OCID пользователя, fingerprint, OCID compartment и код региона.
5. Создайте SSH-ключ: `ssh-keygen -t ed25519`. В GitHub нужен только публичный файл `.pub`.

## 2. GitHub Secrets
В Settings → Secrets and variables → Actions добавьте:

| Secret | Значение |
|---|---|
| OCI_TENANCY_OCID | OCID tenancy |
| OCI_USER_OCID | OCID пользователя |
| OCI_FINGERPRINT | Fingerprint API key |
| OCI_PRIVATE_KEY | Полное содержимое приватного PEM API key |
| OCI_REGION | Код home region, например eu-zurich-1 |
| OCI_COMPARTMENT_OCID | OCID compartment |
| SSH_PUBLIC_KEY | Публичный SSH-ключ одной строкой |

Никогда не коммитьте приватные ключи или AWG-профили.

## 3. Запуск
Actions → Deploy AmneziaWG → Run workflow → `apply`. Дождитесь окончания. При `out of host capacity` повторите позже или измените номер availability domain в `infra/variables.tf`.

Workflow выведет публичный IP. Установка AWG продолжается на самой VM после запуска и необходимых перезагрузок.

## 4. Получение профиля
Когда установка завершилась, подключитесь (замените IP):

```bash
ssh -i ~/.ssh/id_ed25519 ubuntu@PUBLIC_IP
sudo install -m 600 -o ubuntu -g ubuntu /root/awg/my_phone.conf /tmp/my_phone.conf
exit
```

На своём компьютере:

```bash
scp -i ~/.ssh/id_ed25519 ubuntu@PUBLIC_IP:/tmp/my_phone.conf .
ssh -i ~/.ssh/id_ed25519 ubuntu@PUBLIC_IP 'sudo rm -f /tmp/my_phone.conf'
```

Для другого устройства создайте отдельный профиль: `sudo bash /root/awg/manage_amneziawg.sh add my_laptop`.

## 5. Удаление
Actions → Deploy AmneziaWG → Run workflow → `destroy`. Workflow использует Terraform state artifact последнего успешного запуска (хранится 90 дней). Если artifact истёк, не запускайте повторный apply поверх существующих ресурсов: сначала восстановите state.

## Стоимость и ограничения
Oracle Always Free Ampere A1 предоставляет до 1,500 OCPU-hours и 9,000 GB-hours в месяц (эквивалент 2 OCPU/12 GB при работе весь месяц); этот проект использует 1 OCPU/6 GB. Ресурсы Always Free доступны в home region, но свободная ARM capacity не гарантирована. Убедитесь в Oracle Console, что каждый ресурс помечен Always Free eligible. Бесплатный тариф требует регистрации и может потребовать банковскую карту для проверки. Не переходите на Pay As You Go и не создавайте платные ресурсы. Oracle может менять условия; 24/7 не гарантируется.

## Безопасность
SSH сейчас открыт с любого IPv4-адреса и защищён ключом. После запуска ограничьте `ssh_ingress_cidr` в `infra/variables.tf` до своего публичного IP в формате `x.x.x.x/32`. Terraform state сохраняется в Actions artifact — ограничьте доступ к репозиторию.
