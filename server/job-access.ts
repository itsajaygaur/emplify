import type { Request, Response } from "express";
import sql, { getPool } from "./dbSql";
import { hasRole } from "./helper";

export const ASSIGNED_JOBS_ONLY =
  "You can only access jobs assigned to you.";

/**
 * Name to scope job access by, or null when this user may see every job.
 *
 * A functional leader who is not also an HR leader or admin is limited to
 * rows in job_reviewers whose reviewer matches the AD display name stored on
 * the JWT (givenName + " " + sn). An empty string means they are scoped but
 * have no name to match, so every job lookup must fail closed.
 */
export function functionalLeaderScope(
  user: { group?: string; name?: string } | undefined
): string | null {
  if (!user) return null;
  if (hasRole(user, "admin") || hasRole(user, "hrleader")) return null;
  if (!hasRole(user, "functionalleader")) return null;
  return (user.name ?? "").trim();
}

export async function isJobAssignedTo(
  reviewer: string,
  target: {
    jobId?: number | null;
    jobCode?: string | null;
    notificationId?: number | null;
  }
): Promise<boolean> {
  if (!reviewer) return false;

  const jobId = target.jobId ?? null;
  const jobCode = target.jobCode?.trim() ? target.jobCode.trim() : null;
  const notificationId = target.notificationId ?? null;
  if (jobId == null && jobCode == null && notificationId == null) return false;

  const pool = await getPool();
  const result = await pool
    .request()
    .input("reviewer", sql.NVarChar(255), reviewer)
    .input("jobId", sql.Int, jobId)
    .input("jobCode", sql.NVarChar(50), jobCode)
    .input("notificationId", sql.Int, notificationId)
    .query(`
      SELECT TOP 1 1 AS ok
      FROM dbo.jobs j
      INNER JOIN dbo.job_reviewers jr
        ON jr.job_id = j.id AND jr.reviewer = @reviewer
      WHERE j.is_active = 1
        AND (@jobId IS NULL OR j.id = @jobId)
        AND (@jobCode IS NULL OR j.job_code = @jobCode)
        AND (
          @notificationId IS NULL
          OR EXISTS (
            SELECT 1
            FROM dbo.notifications n
            WHERE n.id = @notificationId AND n.job_id = j.id
          )
        )
        AND (
          @jobId IS NOT NULL
          OR @jobCode IS NOT NULL
          OR @notificationId IS NOT NULL
        )
    `);

  return result.recordset.length > 0;
}

/** Returns true when the response has already been sent as 403. */
export async function denyUnassignedJob(
  req: Request,
  res: Response,
  target: { jobId?: number | null; jobCode?: string | null }
): Promise<boolean> {
  const scope = functionalLeaderScope(req.user);
  if (scope === null) return false;
  if (await isJobAssignedTo(scope, target)) return false;
  res.status(403).json({ message: ASSIGNED_JOBS_ONLY });
  return true;
}
