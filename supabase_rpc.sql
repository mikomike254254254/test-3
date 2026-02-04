-- SQL for Supabase RPCs to handle atomic operations

-- 1. Approve Milestone and Release Escrow
CREATE OR REPLACE FUNCTION approve_milestone_v1(
  p_milestone_id UUID,
  p_project_id UUID,
  p_amount DECIMAL,
  p_user_id UUID,
  p_reason TEXT
) RETURNS VOID AS $$
DECLARE
  v_new_balance DECIMAL;
BEGIN
  -- 1. Update milestone status
  UPDATE milestones
  SET status = 'approved', updated_at = NOW()
  WHERE id = p_milestone_id;

  -- 2. Update project escrow balance
  UPDATE projects
  SET escrow_balance = escrow_balance - p_amount, updated_at = NOW()
  WHERE id = p_project_id
  RETURNING escrow_balance INTO v_new_balance;

  -- 3. Create escrow transaction record
  INSERT INTO escrow_transactions (
    project_id, transaction_type, amount, running_balance, created_by, reason
  ) VALUES (
    p_project_id, 'release', p_amount, v_new_balance, p_user_id, p_reason
  );

  -- 4. Create audit log
  INSERT INTO audit_logs (
    actor_id, action, resource_type, resource_id, payload
  ) VALUES (
    p_user_id, 'approve_milestone', 'milestone', p_milestone_id,
    jsonb_build_object('amount', p_amount, 'project_id', p_project_id)
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Handle Paystack Deposit
CREATE OR REPLACE FUNCTION handle_deposit_v1(
  p_project_id UUID,
  p_amount DECIMAL,
  p_payment_id TEXT,
  p_reason TEXT
) RETURNS VOID AS $$
DECLARE
  v_new_balance DECIMAL;
BEGIN
  -- 1. Update project escrow balance and status
  UPDATE projects
  SET
    escrow_balance = escrow_balance + p_amount,
    status = 'deposit_paid',
    updated_at = NOW()
  WHERE id = p_project_id
  RETURNING escrow_balance INTO v_new_balance;

  -- 2. Create escrow transaction record
  INSERT INTO escrow_transactions (
    project_id, transaction_type, amount, running_balance, reason
  ) VALUES (
    p_project_id, 'deposit', p_amount, v_new_balance, p_reason
  );

  -- 3. Create audit log
  INSERT INTO audit_logs (
    action, resource_type, resource_id, payload
  ) VALUES (
    'deposit_received', 'project', p_project_id,
    jsonb_build_object('amount', p_amount, 'payment_id', p_payment_id)
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
