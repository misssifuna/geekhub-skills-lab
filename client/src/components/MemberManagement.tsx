import { useEffect, useMemo, useState } from "react";
import {
  ArrowLeft,
  Building2,
  CheckCircle2,
  Circle,
  ClipboardCheck,
  Mail,
  RefreshCw,
  Search,
  ShieldCheck,
  Users,
} from "lucide-react";
import { supabase } from "../lib/supabase";
import { useAuth } from "../contexts/AuthContext";
import type { MemberRole } from "../contexts/AuthContext";

type RoleAssignment ={
  id: string;
  member_id: string;
  role: MemberRole;
  department_id: string | null;
  assigned_by: string | null;
  assigned_at: string;
};

type Member = {
  id: string;
  display_name: string;
  email: string;
  status: string;
  roles: string[];
  roleAssignments: RoleAssignment[];
  departments: string[];
};

type OnboardingProgress = {
  handbook_read: boolean;
  code_of_conduct_acknowledged: boolean;
  orientation_completed: boolean;
  updated_at: string;
};

type Props = {
  onBack: () => void;
};

export default function MemberManagement({ onBack }: Props) {
  const { user, profile, refreshProfile } = useAuth();
  const [members, setMembers] = useState<Member[]>([]);
  const [searchTerm, setSearchTerm] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);
  const [selectedMember, setSelectedMember] = useState<Member | null>(null);
  const [onboarding, setOnboarding] = useState<OnboardingProgress | null>(null);
  const [onboardingLoading, setOnboardingLoading] = useState(false);
  const [onboardingError, setOnboardingError] = useState<string | null>(null);

  const [roleToAssign, setRoleToAssign] =
    useState<MemberRole>("LEARNER");

  const [roleChangeValues, setRoleChangeValues] =
    useState<Record<string, MemberRole>>({});

  const [roleActionLoading, setRoleActionLoading] = useState(false);
  const [roleActionError, setRoleActionError] = useState<string | null>(null);
  const [roleActionSuccess, setRoleActionSuccess] = useState<string | null>(null);

  const isAdmin = profile?.role === "ADMIN";

  useEffect(() => {
    let active = true;

    const loadMembers = async () => {
      setLoading(true);
      setError(null);

      const [
        profilesResult,
        rolesResult,
        memberDepartmentsResult,
        departmentsResult,
      ] = await Promise.all([
        supabase
          .from("profiles")
          .select("id, display_name, email, status")
          .order("display_name"),
        supabase
          .from("role_assignments")
          .select("id, member_id, role, department_id, assigned_by, assigned_at"),
        supabase
          .from("member_departments")
          .select("member_id, department_id"),
        supabase
          .from("departments")
          .select("id, name"),
      ]);

      if (!active) return;

      const queryError =
        profilesResult.error ||
        rolesResult.error ||
        memberDepartmentsResult.error ||
        departmentsResult.error;

      if (queryError) {
        setError(queryError.message);
        setLoading(false);
        return;
      }

      const roleAssignmentsByMember = new Map<string, RoleAssignment[]>();

      for (const assignment of rolesResult.data ?? []) {
        const current = roleAssignmentsByMember.get(assignment.member_id) ?? [];

        current.push(assignment);
        roleAssignmentsByMember.set(assignment.member_id, current);
      }

      const departmentNames = new Map(
        (departmentsResult.data ?? []).map((department) => [
          department.id,
          department.name,
        ]),
      );

      const departmentsByMember = new Map<string, string[]>();
      for (const assignment of memberDepartmentsResult.data ?? []) {
        const name = departmentNames.get(assignment.department_id);
        if (!name) continue;

        const current =
          departmentsByMember.get(assignment.member_id) ?? [];
        if (!current.includes(name)) current.push(name);
        departmentsByMember.set(assignment.member_id, current);
      }

      const loadedMembers: Member[] = (profilesResult.data ?? []).map(
        (profile) => ({
          id: profile.id,
          display_name: profile.display_name || "Unnamed member",
          email: profile.email || "No email recorded",
          status: profile.status,
          roles: [
            ...new Set(
              (roleAssignmentsByMember.get(profile.id) ?? []).map(
                (assignment) => assignment.role,
              ),
             ),
          ],
          roleAssignments: roleAssignmentsByMember.get(profile.id) ?? [],
          departments: departmentsByMember.get(profile.id) ?? [],
        }),
      );

      setMembers(loadedMembers);

      setSelectedMember((current) =>
        current
          ? loadedMembers.find((member) => member.id === current.id) ?? current
          : null,
      );

      setLoading(false);
    };

    void loadMembers();

    return () => {
      active = false;
    };
  }, [reloadKey]);

  useEffect(() => {
  let active = true;

  const loadOnboarding = async () => {
    if (!selectedMember) {
      setOnboarding(null);
      setOnboardingError(null);
      return;
    }

    setOnboardingLoading(true);
    setOnboardingError(null);
    setOnboarding(null);

    const { data, error } = await supabase
      .from("onboarding_progress")
      .select(
        "handbook_read, code_of_conduct_acknowledged, orientation_completed, updated_at",
      )
      .eq("user_id", selectedMember.id)
      .maybeSingle();

    if (!active) return;

    if (error) {
      setOnboardingError(error.message);
    } else {
      setOnboarding(data);
    }

    setOnboardingLoading(false);
  };

  void loadOnboarding();

  return () => {
    active = false;
  };
}, [selectedMember]);


  const activateMember = async () => {
    if (!isAdmin || !selectedMember || selectedMember.status !== "INVITED" || roleActionLoading) return;

    setRoleActionLoading(true);
    setRoleActionError(null);
    setRoleActionSuccess(null);

    try {
      const { error } = await supabase.rpc("activate_member", {
        target_member_id: selectedMember.id,
      });

      if (error) throw error;

      setRoleActionSuccess("Member account activated successfully.");
      setReloadKey((current) => current + 1);
    } catch (error) {
      setRoleActionError(
        error instanceof Error ? error.message : "Unable to activate this member.",
      );
    } finally {
      setRoleActionLoading(false);
    }
  };

  const assignRole = async () => {
    if (!isAdmin || !selectedMember || roleActionLoading) return;

    setRoleActionLoading(true);
    setRoleActionError(null);
    setRoleActionSuccess(null);

    try {
      const { error } = await supabase.rpc("assign_member_role", {
        p_member_id: selectedMember.id,
        p_role: roleToAssign,
      });

      if (error) throw error;

      setRoleActionSuccess(`${roleToAssign} role assigned successfully.`);
      setReloadKey((current) => current + 1);

      if (selectedMember.id === user?.id) {
        await refreshProfile();
      }
    } catch (error) {
      setRoleActionError(
        error instanceof Error ? error.message : "Unable to assign role.",
      );
    } finally {
      setRoleActionLoading(false);
    }
  };

  const changeRole = async (assignmentId: string) => {
    if (!isAdmin || roleActionLoading) return;

    const newRole = roleChangeValues[assignmentId];
    if (!newRole) return;

    setRoleActionLoading(true);
    setRoleActionError(null);
    setRoleActionSuccess(null);

    try {
      const { error } = await supabase.rpc("change_member_role", {
        p_assignment_id: assignmentId,
        p_new_role: newRole,
      });

      if (error) throw error;

      setRoleActionSuccess(`Role changed to ${newRole} successfully.`);
      setReloadKey((current) => current + 1);

      if (selectedMember?.id === user?.id) {
        await refreshProfile();
      }
    } catch (error) {
      setRoleActionError(
        error instanceof Error ? error.message : "Unable to change role.",
      );
    } finally {
      setRoleActionLoading(false);
    }
  };

  const removeRole = async (assignmentId: string) => {
    if (!isAdmin || roleActionLoading) return;

    setRoleActionLoading(true);
    setRoleActionError(null);
    setRoleActionSuccess(null);

    try {
      const { error } = await supabase.rpc("remove_member_role", {
        p_assignment_id: assignmentId,
      });

      if (error) throw error;

      setRoleActionSuccess("Role assignment removed successfully.");
      setReloadKey((current) => current + 1);

      if (selectedMember?.id === user?.id) {
        await refreshProfile();
      }
    } catch (error) {
      setRoleActionError(
        error instanceof Error ? error.message : "Unable to remove role.",
      );
    } finally {
      setRoleActionLoading(false);
    }
  };

  const filteredMembers = useMemo(() => {
    const term = searchTerm.trim().toLowerCase();
    if (!term) return members;

    return members.filter((member) =>
      [
        member.display_name,
        member.email,
        member.status,
        ...member.roles,
        ...member.departments,
      ]
        .join(" ")
        .toLowerCase()
        .includes(term),
    );
  }, [members, searchTerm]);

  const activeCount = members.filter(
    (member) => member.status === "ACTIVE",
  ).length;
  const invitedCount = members.filter(
    (member) => member.status === "INVITED",
  ).length;
  const suspendedCount = members.filter(
    (member) => member.status === "SUSPENDED",
  ).length;

    const globalAdminCount = members.reduce(
    (count, member) =>
      count +
      member.roleAssignments.filter(
        (assignment) =>
          assignment.department_id === null &&
          assignment.role === "ADMIN",
      ).length,
    0,
  );

  if (selectedMember) {
    const globalRoleAssignments = selectedMember.roleAssignments.filter(
    (assignment) => assignment.department_id === null,
  );

  const departmentRoleAssignments = selectedMember.roleAssignments.filter(
    (assignment) => assignment.department_id !== null,
  );

  const availableRoles: MemberRole[] = [
    "ADMIN",
    "TRAINER",
    "SUPERVISOR",
    "LEARNER",
  ];
  const onboardingItems = [
    {
      label: "Read the GeekHub handbook",
      completed: onboarding?.handbook_read ?? false,
    },
    {
      label: "Acknowledge the code of conduct",
      completed: onboarding?.code_of_conduct_acknowledged ?? false,
    },
    {
      label: "Complete orientation",
      completed: onboarding?.orientation_completed ?? false,
    },
  ];

  return (
    <section className="member-management">
      <button
        className="back-button"
        onClick={() => setSelectedMember(null)}
      >
        <ArrowLeft size={15} />
        Back to member directory
      </button>

      <div className="member-management-heading">
        <div>
          <div className="eyebrow">
            <ShieldCheck size={13} />
            GEEKHUB SKILLS LAB · MEMBER PROFILE
          </div>
          <h1>{selectedMember.display_name}</h1>
          <p className="subheading">
            Individual account and onboarding information.
          </p>
        </div>
      </div>

      <div className="member-profile-grid">
        <div className="panel member-profile-card">
          <h2>Personal information</h2>

          <div className="member-profile-avatar">
            {selectedMember.display_name
              .split(" ")
              .filter(Boolean)
              .slice(0, 2)
              .map((part) => part[0])
              .join("")
              .toUpperCase()}
          </div>

          <div className="member-profile-detail">
            <span className="member-field-label">FULL NAME</span>
            <strong>{selectedMember.display_name}</strong>
          </div>

          <div className="member-profile-detail">
            <span className="member-field-label">EMAIL ADDRESS</span>
            <strong>{selectedMember.email}</strong>
          </div>

          <div className="member-profile-detail">
            <span className="member-field-label">MEMBER ID</span>
            <code>{selectedMember.id}</code>
          </div>

          <div className="member-profile-detail">
            <span className="member-field-label">ACCOUNT STATUS</span>
            <span
              className={`member-status ${selectedMember.status.toLowerCase()}`}
            >
              {selectedMember.status}
            </span>
          </div>
        </div>


        <div className="panel member-profile-card">
          <h2>Roles and departments</h2>

          <div className="member-profile-detail">
            <span className="member-field-label">ASSIGNED ROLES</span>
            <div className="member-tags">
              {selectedMember.roles.length > 0 ? (
                selectedMember.roles.map((role) => (
                  <span className="member-role-tag" key={role}>
                    {role}
                  </span>
                ))
              ) : (
                <span className="member-muted">No role assigned</span>
              )}
            </div>
          </div>

          {isAdmin && (
            <div className="role-management-section">
              {selectedMember.status === "INVITED" && (
                <div className="role-management-form">
                  <div>
                    <h3>Activate member account</h3>
                    <p>Activate this invited account after confirming the person has accepted the invitation.</p>
                  </div>
                  <button
                    className="primary-button"
                    onClick={() => void activateMember()}
                    disabled={roleActionLoading}
                  >
                    {roleActionLoading ? "Activating…" : "Activate member"}
                  </button>
                </div>
              )}

              <h3>Assign a global role</h3>
              <p>
                Assign an additional role to this member.
              </p>

              <div className="role-management-form">
                <select
                  value={roleToAssign}
                  onChange={(event) =>
                    setRoleToAssign(event.target.value as MemberRole)
                  }
                  disabled={roleActionLoading}
                >
                  {availableRoles.map((role) => (
                    <option key={role} value={role}>
                      {role}
                    </option>
                  ))}
                </select>

                <button
                  className="primary-button"
                  onClick={assignRole}
                  disabled={
                    roleActionLoading ||
                    globalRoleAssignments.some(
                      (assignment) => assignment.role === roleToAssign,
                    )
                  }
                >
                  Assign role
                </button>
              </div>

              {globalRoleAssignments.some(
                (assignment) => assignment.role === roleToAssign,
              ) && (
                <p className="member-muted">
                  This member already has that global role.
                </p>
              )}

              <h3>Manage global assignments</h3>

              {globalRoleAssignments.length === 0 ? (
                <p className="member-muted">
                  No global role assignments.
                </p>
              ) : (
                <div className="role-assignment-list">
                  {globalRoleAssignments.map((assignment) => {
                    const selectedRole =
                      roleChangeValues[assignment.id] ?? assignment.role;

                    const isLastGlobalAdmin =
                      assignment.role === "ADMIN" &&
                      globalAdminCount <= 1;

                    const isLastMemberRole =
                      selectedMember.roleAssignments.length <= 1;

                    return (
                      <div
                        className="role-assignment-row"
                        key={assignment.id}
                      >
                        <strong>{assignment.role}</strong>

                        <select
                          value={selectedRole}
                          onChange={(event) =>
                            setRoleChangeValues((current) => ({
                              ...current,
                              [assignment.id]: event.target.value as MemberRole,
                            }))
                          }
                          disabled={roleActionLoading}
                        >
                          <option value={assignment.role}>
                            {assignment.role}
                          </option>

                          {availableRoles
                            .filter(
                              (role) =>
                                role !== assignment.role &&
                                !globalRoleAssignments.some(
                                  (other) =>
                                    other.id !== assignment.id &&
                                    other.role === role,
                                ),
                            )
                            .map((role) => (
                              <option key={role} value={role}>
                                {role}
                              </option>
                            ))}
                        </select>

                        <button
                          className="secondary-button"
                          onClick={() => changeRole(assignment.id)}
                          disabled={
                            roleActionLoading ||
                            selectedRole === assignment.role ||
                            isLastGlobalAdmin
                          }
                        >
                          Change
                        </button>

                        <button
                          className="secondary-button"
                          onClick={() => removeRole(assignment.id)}
                          disabled={
                            roleActionLoading ||
                            isLastMemberRole ||
                            isLastGlobalAdmin
                          }
                        >
                          Remove
                        </button>
                      </div>
                    );
                  })}
                </div>
              )}

              {globalAdminCount <= 1 && (
                <p className="member-muted">
                  The final global administrator cannot be demoted or removed.
                </p>
              )}

              {roleActionError && (
                <div className="member-error" role="alert">
                  {roleActionError}
                </div>
              )}

              {roleActionSuccess && (
                <p className="role-action-success" role="status">
                  {roleActionSuccess}
                </p>
              )}
            </div>
          )}

          <div className="member-profile-detail">
            <span className="member-field-label">
              DEPARTMENTS
            </span>
            <div className="member-tags">
              {selectedMember.departments.length > 0 ? (
                selectedMember.departments.map((department) => (
                  <span className="member-role-tag" key={department}>
                    {department}
                  </span>
                ))
              ) : (
                <span className="member-muted">Unassigned</span>
              )}
            </div>
          </div>

          {departmentRoleAssignments.length > 0 && (
            <div className="member-profile-detail">
              <span className="member-field-label">
                DEPARTMENT-SCOPED ROLES
              </span>
              <div className="member-tags">
                {departmentRoleAssignments.map((assignment) => (
                  <span
                    className="member-role-tag"
                    key={assignment.id}
                  >
                    {assignment.role} · Department-specific
                  </span>
                ))}
              </div>
            </div>
          )}
        </div>
        <div className="panel member-profile-card member-onboarding-card">
          <div className="member-profile-section-heading">
            <ClipboardCheck size={18} />
            <div>
              <h2>Onboarding progress</h2>
              <p>Required member onboarding milestones.</p>
            </div>
          </div>

          {onboardingLoading ? (
            <div className="empty-state">
              Loading onboarding progress…
            </div>
          ) : onboardingError ? (
            <div className="member-error" role="alert">
              <strong>Unable to load onboarding progress</strong>
              <p>{onboardingError}</p>
            </div>
          ) : (
            <div className="member-onboarding-list">
              {onboardingItems.map((item) => (
                <div className="member-onboarding-item" key={item.label}>
                  {item.completed ? (
                    <CheckCircle2 size={18} className="completed" />
                  ) : (
                    <Circle size={18} className="incomplete" />
                  )}
                  <span>{item.label}</span>
                  <strong>
                    {item.completed ? "Completed" : "Not started"}
                  </strong>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </section>
  );
}

  return (
    <section className="member-management">
      <button className="back-button" onClick={onBack}>
        <ArrowLeft size={15} />
        Back to administration
      </button>

      <div className="member-management-heading">
        <div>
          <div className="eyebrow">
            <ShieldCheck size={13} />
            GEEKHUB SKILLS LAB · ADMINISTRATION
          </div>
          <h1>Member Management</h1>
          <p className="subheading">
            View member profiles, account status, assigned roles and
            departments.
          </p>
        </div>

        <button
          className="secondary-button"
          onClick={() => setReloadKey((current) => current + 1)}
          disabled={loading}
        >
          <RefreshCw size={14} />
          Refresh
        </button>
      </div>

      <div className="member-summary-grid">
        <div className="member-summary-card">
          <Users size={17} />
          <span>Total members</span>
          <strong>{members.length}</strong>
        </div>
        <div className="member-summary-card">
          <span className="member-status-dot active" />
          <span>Active</span>
          <strong>{activeCount}</strong>
        </div>
        <div className="member-summary-card">
          <span className="member-status-dot invited" />
          <span>Invited</span>
          <strong>{invitedCount}</strong>
        </div>
        <div className="member-summary-card">
          <span className="member-status-dot suspended" />
          <span>Suspended</span>
          <strong>{suspendedCount}</strong>
        </div>
      </div>

      <div className="panel member-directory-panel">
        <div className="member-directory-toolbar">
          <div>
            <h2>Member directory</h2>
            <p>
              {filteredMembers.length} of {members.length} members
            </p>
          </div>

          <label className="search-field member-search">
            <Search size={15} />
            <input
              type="search"
              placeholder="Search members, roles or departments..."
              value={searchTerm}
              onChange={(event) => setSearchTerm(event.target.value)}
            />
          </label>
        </div>

        {loading ? (
          <div className="empty-state">Loading member directory…</div>
        ) : error ? (
          <div className="member-error" role="alert">
            <strong>Unable to load members</strong>
            <p>{error}</p>
            <button
              className="secondary-button"
              onClick={() => setReloadKey((current) => current + 1)}
            >
              Try again
            </button>
          </div>
        ) : filteredMembers.length === 0 ? (
          <div className="empty-state">
            {members.length === 0
              ? "No member profiles were found."
              : "No members match your search."}
          </div>
        ) : (
          <div className="member-list">
            {filteredMembers.map((member) => (
              <article className="member-row" key={member.id}>
                <div className="member-avatar">
                  {member.display_name
                    .split(" ")
                    .filter(Boolean)
                    .slice(0, 2)
                    .map((part) => part[0])
                    .join("")
                    .toUpperCase()}
                </div>

                <div className="member-identity">
                  <strong>{member.display_name}</strong>
                  <span>
                    <Mail size={12} />
                    {member.email}
                  </span>
                </div>

                <div className="member-roles">
                  <span className="member-field-label">ROLE</span>
                  <div className="member-tags">
                    {member.roles.length > 0 ? (
                      member.roles.map((role) => (
                        <span className="member-role-tag" key={role}>
                          {role}
                        </span>
                      ))
                    ) : (
                      <span className="member-muted">No role assigned</span>
                    )}
                  </div>
                </div>

                <div className="member-departments">
                  <span className="member-field-label">DEPARTMENT</span>
                  <span className="member-department-value">
                    <Building2 size={13} />
                    {member.departments.length > 0
                      ? member.departments.join(", ")
                      : "Unassigned"}
                  </span>
                </div>

                <span
                  className={`member-status ${member.status.toLowerCase()}`}
                >
                  {member.status}
                </span>
		<button
                  className="secondary-button member-view-profile"
                  onClick={() => setSelectedMember(member)}
                >
                  View profile
                </button>
              </article>
            ))}
          </div>
        )}
      </div>
    </section>
  );
}
