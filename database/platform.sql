create table if not exists public.approvals (
  id uuid primary key default gen_random_uuid(),
  rfq_id uuid references public.rfqs(id) on delete cascade,
  quotation_id uuid references public.quotations(id) on delete cascade,
  approver_id uuid references public.users(id) on delete cascade,
  status text not null default 'pending',
  level integer not null default 1,
  comments text,
  decided_by uuid references public.users(id) on delete set null,
  decided_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_approvals_rfq_id on public.approvals (rfq_id);
create index if not exists idx_approvals_quotation_id on public.approvals (quotation_id);
create index if not exists idx_approvals_status on public.approvals (status);

create table if not exists public.purchase_orders (
  id uuid primary key default gen_random_uuid(),
  po_number text not null unique,
  rfq_id uuid references public.rfqs(id) on delete set null,
  quotation_id uuid references public.quotations(id) on delete set null,
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  buyer_id uuid not null references public.users(id) on delete cascade,
  total_amount numeric not null default 0,
  status text not null default 'draft',
  issued_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_purchase_orders_vendor_id on public.purchase_orders (vendor_id);
create index if not exists idx_purchase_orders_rfq_id on public.purchase_orders (rfq_id);
create index if not exists idx_purchase_orders_quotation_id on public.purchase_orders (quotation_id);

create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  invoice_number text not null unique,
  po_id uuid not null references public.purchase_orders(id) on delete cascade,
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  subtotal numeric not null default 0,
  tax_amount numeric not null default 0,
  total_amount numeric not null default 0,
  status text not null default 'draft',
  due_date timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_invoices_po_id on public.invoices (po_id);
create index if not exists idx_invoices_vendor_id on public.invoices (vendor_id);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  title text not null,
  message text not null,
  type text not null,
  entity_id uuid,
  entity_type text,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_notifications_user_id on public.notifications (user_id);
create index if not exists idx_notifications_read_at on public.notifications (read_at);

create table if not exists public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  action text not null,
  module text not null,
  entity_id jsonb,
  metadata jsonb not null default '{}'::jsonb,
  ip_address text,
  created_at timestamptz not null default now()
);

create index if not exists idx_activity_logs_user_id on public.activity_logs (user_id);
create index if not exists idx_activity_logs_created_at on public.activity_logs (created_at);

create table if not exists public.settings (
  id uuid primary key default gen_random_uuid(),
  category text not null,
  key text not null,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  unique (category, key)
);

create index if not exists idx_settings_category on public.settings (category);
