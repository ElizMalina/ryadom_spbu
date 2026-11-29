import { NextRequest, NextResponse } from 'next/server';
import { backendAuthEnabled, backendAuthError, forwardBackendAuth } from '@/modules/auth/server/backend-auth';
import { getDemoUser } from '@/modules/auth/server/demo-auth';
import { removeMeetingForUser } from '@/modules/events/server/demo-events';

export const runtime = 'nodejs';
export const dynamic = 'force-dynamic';
const headers = { 'Cache-Control': 'no-store' };

export async function DELETE(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const participationOnly = request.nextUrl.searchParams.get('scope') === 'assigned';
  if (backendAuthEnabled()) {
    if (!/^[0-9a-f-]{36}$/i.test(id)) return backendAuthError(404, 'not_found');
    const suffix = participationOnly ? '/participation' : '';
    return forwardBackendAuth(request, `/api/v1/events/${encodeURIComponent(id)}${suffix}`);
  }
  const user = await getDemoUser();
  if (!user) return NextResponse.json({ error: 'unauthenticated' }, { status: 401, headers });
  if (!/^[0-9a-f-]{36}$/i.test(id)) return NextResponse.json({ error: 'not_found' }, { status: 404, headers });
  try {
    const result = await removeMeetingForUser(user, id, participationOnly);
    if (!result) return NextResponse.json({ error: 'not_found' }, { status: 404, headers });
    return NextResponse.json({ action: result }, { headers });
  } catch {
    return NextResponse.json({ error: 'storage_unavailable' }, { status: 503, headers });
  }
}
