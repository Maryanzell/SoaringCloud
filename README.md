# 升云中国官网 · 静态站（GitHub Pages + Supabase 账号）

纯前端单页站：`index.html` 里 CSS / JS 全部内联，图片在 `assets/`，账号系统用 Supabase（邮箱验证码登录）。

## 目录

```
soaring-cloud-site/
├── index.html            网站本体（Supabase 密钥已预填）
├── assets/               站内所有图片
├── supabase-schema.sql   账号表、字段、权限、注销函数（可重复执行）
├── README.md             本文件
└── .nojekyll             让 GitHub Pages 按原样输出静态文件
```

## 一、必须做：打开验证码邮件模板

不打开这个，注册后邮箱只会收到"点击确认"的链接，收不到 6 位数字。

左侧 **Authentication → Emails → Confirm signup**，在模板里加一行（放在任意位置都行）：

```html
<h2 style="font-size:28px;letter-spacing:8px;text-align:center">{{ .Token }}</h2>
```

保存。若想让邮件更好看，可把整段模板替换成：

```html
<h2>升云 · 云际虹彩汇</h2>
<p>你的验证码是：</p>
<h1 style="font-size:34px;letter-spacing:10px">{{ .Token }}</h1>
<p>10 分钟内有效。如非本人操作请忽略本邮件。</p>
```

## 二、跑一次数据库脚本

**SQL Editor → New query → 粘贴 `supabase-schema.sql` → Run。**
脚本可以重复执行：会补齐 `nickname / phone / gender / birthday` 字段、重设权限、创建注销函数。

## 三、密钥（已预填，一般不用改）

`index.html` 顶部已经是：

```js
const SUPABASE_URL = 'https://iiywjripipotnxnmafih.supabase.co';
const SUPABASE_ANON_KEY = 'sb_publishable_...';
```

换项目时才需要改这两行。`publishable / anon` 是公开密钥，放前端没问题；**不要**放 `service_role`。

## 四、上传 GitHub → 开启 Pages

1. 新建仓库 → Add file / 直接访问 `github.com/用户名/仓库名/upload/main`。
2. 把 `index.html`、`assets` 文件夹、`supabase-schema.sql`、`README.md`、`.nojekyll` 拖进去（**在文件夹内部全选**，不要拖外层文件夹）。
3. Commit → Settings → Pages → Source 选 `Deploy from a branch` → `main` + `/(root)` → Save。
4. 1–2 分钟后拿到 `https://用户名.github.io/仓库名/`。
5. 回到 Supabase → **Authentication → URL Configuration**，Site URL 与 Redirect URLs 都填这个网址（忘记密码的邮件要用）。

## 五、等级与彩云点规则（前端自动换算）

| 等级 | 名称 | 彩云点门槛 | 主色 |
| --- | --- | --- | --- |
| 0 | 烟岚会员 MIST | 0 | #505F79 灰 |
| 1 | 霓虹会员 IRIS | 500 | #1F5465 青 |
| 2 | 彩霞会员 RAINBOW | 1300 | #1E1C4E 紫 |
| 3 | 云端会员 CLOUD | 3000 | #1F3F66 蓝 |

彩云点来源：升云系酒店 1 晚 = 50；商场 / 云裳商城累计每满 100 元 = 50；推荐新会员 = 100 点/人。
等级不入库，由 `points` 实时计算，后台改点数即时生效：

```sql
update public.profiles set points = 1300 where email = '你的邮箱@example.com';
```

## 六、账号功能

- 注册：邮箱 + 密码 → 收 6 位验证码 → 输码即登录
- 登录：邮箱 + 密码（已验证的账号）
- 设置：昵称 / 手机号 / 性别（含"不愿透露"）/ 生日，可保存
- 重设密码：发重置邮件
- 退出登录、注销账号（调用 `delete_my_account`，永久删除）

## 七、常见问题

| 现象 | 处理 |
| --- | --- |
| 邮件里没有 6 位数字 | 第一步的模板没改，或改的是别的模板（要改 **Confirm signup**） |
| 收不到邮件 | 先看垃圾箱；免费版每小时限几封，等一会儿点"重新发送" |
| 验证码错误 | 验证码 10 分钟过期，重新发送；注意别复制到空格 |
| 点验证码后提示 expired | 同上，重新获取 |
| 等级一直不变 | 点数没写进去，用 SQL 改 `points`；等级是按点数算的 |
| 注销报错 function not found | `supabase-schema.sql` 没跑完，重跑一次 |
| 页面 404 | `index.html` 不在仓库根目录 |
| 忘记密码邮件跳错地址 | URL Configuration 的 Site URL 没填线上地址 |

## 八、说明

- 图片全部在 `assets/`，不依赖外链图床。
- 桌面端加载高清图，手机端自动用轻量版；开屏与滚动只用 transform / opacity，不卡。
- 字体走 `miaoda.feishu.cn` 自托管 Noto Serif SC，断网回落系统宋体。
