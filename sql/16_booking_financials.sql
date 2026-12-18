-- ============================================================================
-- 20 — التفصيل المالي الثابت لكل حجز
-- يُكتب مرة واحدة عند إنشاء الحجز، ويُمنع تعديله أو حذفه من أي أحد.
-- يحتوي: سعر الخدمة، نسبة العمولة وقيمتها، رسوم المنصة، أي رسوم إضافية،
-- صافي مستحق مقدّم الخدمة، والإجمالي المستحق على المريض.
-- لا يُعاد حساب حجز قديم أبدًا عند تغيير الأسعار أو قواعد العمولة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.booking_financials (
  booking_id             uuid primary key references public.bookings (id) on delete cascade,
  service_price_minor    bigint not null check (service_price_minor >= 0),
  commission_rate_bps    integer not null check (commission_rate_bps between 0 and 10000),
  commission_amount_minor bigint not null check (commission_amount_minor >= 0),
  platform_fee_minor     bigint not null default 0 check (platform_fee_minor >= 0),
  additional_fees_minor  bigint not null default 0 check (additional_fees_minor >= 0),
  provider_net_minor     bigint not null check (provider_net_minor >= 0),
  total_minor            bigint not null check (total_minor >= 0),
  currency               char(3) not null check (currency ~ '^[A-Z]{3}$'),
  snapshot               jsonb not null default '{}'::jsonb,
  created_at             timestamptz not null default now()
);

comment on table public.booking_financials is
  'لقطة مالية ثابتة للحجز: تُنشأ مرة واحدة ولا تُعدَّل ولا تُحذف.';

create or replace function app_private.create_booking_financials()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_commission bigint;
  v_platform_fee bigint := 0;
  v_additional bigint := 0;
  v_net bigint;
begin
  v_commission := (new.price_minor * new.commission_rate_bps) / 10000
                  + new.commission_fixed_minor;
  if v_commission > new.price_minor then
    v_commission := new.price_minor;
  end if;
  v_net := new.price_minor - v_commission - v_platform_fee;

  insert into public.booking_financials (
    booking_id, service_price_minor, commission_rate_bps, commission_amount_minor,
    platform_fee_minor, additional_fees_minor, provider_net_minor, total_minor,
    currency, snapshot
  ) values (
    new.id, new.price_minor, new.commission_rate_bps, v_commission,
    v_platform_fee, v_additional, v_net,
    new.price_minor + v_additional + v_platform_fee,
    new.currency,
    jsonb_build_object(
      'booking_type', new.booking_type,
      'unit', 'visit',
      'captured_at', now()
    )
  );

  return null;
end;
$$;

drop trigger if exists bookings_create_financials on public.bookings;
create trigger bookings_create_financials
  after insert on public.bookings
  for each row execute function app_private.create_booking_financials();

-- منع أي تعديل أو حذف: اللقطة المالية لا تتغير.
create or replace function app_private.block_financial_changes()
returns trigger
language plpgsql
as $$
begin
  raise exception 'اللقطة المالية للحجز غير قابلة للتعديل أو الحذف' using errcode = '42501';
end;
$$;

drop trigger if exists booking_financials_immutable on public.booking_financials;
create trigger booking_financials_immutable
  before update or delete on public.booking_financials
  for each row execute function app_private.block_financial_changes();

alter table public.booking_financials enable row level security;

drop policy if exists booking_financials_select on public.booking_financials;
create policy booking_financials_select on public.booking_financials
  for select to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.id = booking_id
        and (
          b.patient_id = auth.uid()
          or app_private.can_manage_provider(b.provider_id)
          or (b.institution_id is not null and app_private.is_staff_of(b.institution_id))
          or app_private.is_super_admin()
        )
    )
  );
