import {
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from "react";
import {
  Award,
  Bell,
  BookOpen,
  BriefcaseBusiness,
  Check,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  ClipboardCheck,
  Clock3,
  GraduationCap,
  LayoutDashboard,
  LifeBuoy,
  LockKeyhole,
  LogOut,
  Menu,
  MessageSquare,
  Search,
  ShieldCheck,
  Sparkles,
  Star,
  Target,
  RotateCw,
  ArrowRight,
  Users,
} from "lucide-react";
import AuthScreen from "./components/AuthScreen";
import PasswordRecoveryScreen from "./components/PasswordRecoveryScreen";
import { useAuth } from "./contexts/AuthContext";
import OnboardingScreen from "./components/OnboardingScreen";
import MemberManagement from "./components/MemberManagement";
import AssignmentManagement from "./components/AssignmentManagement";
import AiReviewWorkspace from "./components/AiReviewWorkspace";
import {
  completeLearningLesson,
  fetchLearningAdministrationOverview,
  fetchLearningOverview,
  startLearningLesson,
  type LearningAdministrationOverview,
  type LearningLesson,
  type LearningOverview,
} from "./lib/learning";
import { supabase } from "./lib/supabase";
import { requestAiMarking } from "./lib/ai-marking";
import { SupabaseLearnerAssessmentRepository } from "./lib/supabase-learner-assessment-repository";
import type {
  AssessmentQuestionDefinition,
  AssessmentResponseValue,
} from "./lib/assessments";

type View =
  | "Admin Dashboard"
  | "Member Management"
  | "Assignment Management"
  | "Learning Administration"
  | "AI Review"
  | "My Workspace"
  | "Learning & Competencies"
  | "Sales Support"
  | "Department"
  | "Speciality"
  | "Course lessons"
  | "Flashcards"
  | "Assessments"
  | "My assignments"
  | "Feedback"
  | "Badges"
  | "Upwork";

const flashcards = [
  {
    front: "What is a CRM?",
    back: "A system and set of practices for organising customer and prospect information, interactions, ownership and follow-up.",
  },
  {
    front: "Is every prospect automatically a Deal?",
    back: "No. A prospect is a researched potential opportunity. Create a Deal when it meets the organisation’s defined opportunity criteria.",
  },
  {
    front: "What is the difference between lifecycle stage and Deal stage?",
    back: "Lifecycle stage describes a contact or company’s relationship with the business. Deal stage describes the progress of a specific sales opportunity.",
  },
  {
    front: "What makes a research note useful?",
    back: "A source, date, concise finding, confidence level and a clear distinction between verified facts and assumptions.",
  },
  {
    front: "Why can aggregate totals produce a misleading conversion rate?",
    back: "The numerator and denominator may represent different people or time periods. A valid rate needs a defined, matching cohort.",
  },
];

const assignments = [
  {
    title: "Build a prospect record",
    detail:
      "Research a Kenyan organisation and create a structured, evidence-based prospect profile.",
    status: "Not started",
    due: "Practical task",
  },
  {
    title: "Map the HubSpot record",
    detail:
      "Identify the correct company, contact, lifecycle and opportunity information in a sample scenario.",
    status: "Not started",
    due: "Practical task",
  },
  {
    title: "Manage an opportunity",
    detail:
      "Recommend evidence-based Deal stage movement, ownership and next actions.",
    status: "Not started",
    due: "Practical task",
  },
  {
    title: "Audit CRM data quality",
    detail:
      "Review sample records for accuracy, duplication, completeness and privacy risks.",
    status: "Not started",
    due: "Practical task",
  },
  {
    title: "Prepare a performance report",
    detail:
      "Define metrics and produce a concise report that explains what the data can and cannot prove.",
    status: "Not started",
    due: "Practical task",
  },
  {
    title: "Professional CRM capstone and portfolio",
    detail:
      "Design a fictional client CRM workflow, complete quality checks, prepare a handover and defend an honest portfolio case study.",
    status: "Not started",
    due: "Capstone project",
  },
];

const questions = [
  {
    question: "Which statement best describes a CRM?",
    options: [
      "A tool used only to send marketing emails",
      "A system for organising customer information and interactions",
      "A replacement for every business process",
      "A list of email addresses",
    ],
    answer: 1,
    explanation:
      "A CRM combines organised records and practices for managing relationships and follow-up.",
  },
  {
    question:
      "A prospect has asked for a proposal outline, but budget and scope are not confirmed. What should you do?",
    options: [
      "Mark the engagement as won",
      "Assume the budget and create a forecast",
      "Record the request and research what remains unknown",
      "Delete the prospect",
    ],
    answer: 2,
    explanation:
      "Record the evidence and unknowns. A request for an outline is not approval to proceed.",
  },
  {
    question: "What is required for a meaningful conversion rate?",
    options: [
      "Any two totals",
      "A matching, clearly defined cohort and period",
      "A large number of website visits",
      "A percentage without a denominator",
    ],
    answer: 1,
    explanation:
      "The numerator and denominator must refer to the same defined population and measurement window.",
  },
];

function App() {
  const {
    session,
    profile,
    loading,
    error,
    isPasswordRecovery,
    refreshProfile,
    signOut,
  } = useAuth();
  const [activeView, setActiveView] = useState<View>("My Workspace");
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [notificationsOpen, setNotificationsOpen] = useState(false);
  const [profileMenuOpen, setProfileMenuOpen] = useState(false);
  const profileMenuRef = useRef<HTMLDivElement>(null);
  const [learningOverview, setLearningOverview] =
    useState<LearningOverview | null>(null);
  const [selectedLearningLessonId, setSelectedLearningLessonId] =
    useState<string | null>(null);
  const [lessonActionLoading, setLessonActionLoading] = useState(false);
  const [lessonActionError, setLessonActionError] = useState<string | null>(
    null,
  );
  const [learningLoading, setLearningLoading] = useState(true);
  const [learningError, setLearningError] = useState<string | null>(null);
  const [learningAdministration, setLearningAdministration] =
    useState<LearningAdministrationOverview | null>(null);
  const [learningAdministrationLoading, setLearningAdministrationLoading] =
    useState(false);
  const [learningAdministrationError, setLearningAdministrationError] =
    useState<string | null>(null);
  const [cardIndex, setCardIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const [quizAnswers, setQuizAnswers] = useState<Record<number, number>>({});
  const [quizSubmitted, setQuizSubmitted] = useState(false);
  const [searchTerm, setSearchTerm] = useState("");
  const [assignmentOpen, setAssignmentOpen] = useState<number | null>(null);
  const [submissionText, setSubmissionText] = useState("");
  const [submittedAssignments, setSubmittedAssignments] = useState<number[]>(
    [],
  );

  useEffect(() => {
    if (!profileMenuOpen) return;

    const handleClickOutside = (event: MouseEvent) => {
      if (
        profileMenuRef.current &&
        !profileMenuRef.current.contains(event.target as Node)
      ) {
        setProfileMenuOpen(false);
        setNotificationsOpen(false);
      }
    };

    document.addEventListener("mousedown", handleClickOutside);

    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
    };
  }, [profileMenuOpen]);

  const loadLearningOverview = useCallback(async () => {
    const learnerId = session?.user.id;

    if (!learnerId) {
      setLearningOverview(null);
      setLearningError(null);
      setLearningLoading(false);
      return;
    }

    setLearningLoading(true);
    setLearningError(null);

    try {
      const data = await fetchLearningOverview(learnerId);
      setLearningOverview(data);
    } catch (error) {
      setLearningError(
        error instanceof Error
          ? error.message
          : "An unexpected error occurred while loading learning data.",
      );
    } finally {
      setLearningLoading(false);
    }
  }, [session?.user.id]);

  useEffect(() => {
    void loadLearningOverview();
  }, [loadLearningOverview]);

  const loadLearningAdministration = useCallback(async () => {
    if (!session?.user.id || profile?.role !== "ADMIN") {
      setLearningAdministration(null);
      setLearningAdministrationError(null);
      setLearningAdministrationLoading(false);
      return;
    }

    setLearningAdministrationLoading(true);
    setLearningAdministrationError(null);

    try {
      const data = await fetchLearningAdministrationOverview();
      setLearningAdministration(data);
    } catch (error) {
      setLearningAdministrationError(
        error instanceof Error
          ? error.message
          : "An unexpected error occurred while loading learning administration.",
      );
    } finally {
      setLearningAdministrationLoading(false);
    }
  }, [session?.user.id, profile?.role]);

  useEffect(() => {
    if (profile?.role === "ADMIN") {
      void loadLearningAdministration();
    } else {
      setLearningAdministration(null);
    }
  }, [loadLearningAdministration, profile?.role]);

  const enrolledPathwayIds = new Set(
  (learningOverview?.enrolments ?? [])
    .filter(
      (enrolment) =>
        enrolment.status === "ACTIVE" ||
        enrolment.status === "COMPLETED",
    )
    .map((enrolment) => enrolment.pathway_id),
);

  const enrolledModuleIds = new Set(
    (learningOverview?.modules ?? [])
      .filter((module) => enrolledPathwayIds.has(module.pathway_id))
      .map((module) => module.id),
  );

  const enrolledLessons = (learningOverview?.lessons ?? []).filter(
    (lesson) => enrolledModuleIds.has(lesson.module_id),
  );

  const completedEnrolledLessons = enrolledLessons.filter((lesson) =>
    (learningOverview?.progress ?? []).some(
      (item) =>
        item.lesson_id === lesson.id && item.status === "COMPLETED",
    ),
  );

  const enrolledLessonCount = enrolledLessons.length;

  const progress =
    enrolledLessonCount > 0
      ? Math.round(
          (completedEnrolledLessons.length / enrolledLessonCount) * 100,
        )
      : 0;
  const score = useMemo(
    () =>
      questions.reduce(
        (total, q, i) => total + (quizAnswers[i] === q.answer ? 1 : 0),
        0,
      ),
    [quizAnswers],
  );
  const learnerNav: { label: View; icon: typeof LayoutDashboard }[] = [
    { label: "My Workspace", icon: LayoutDashboard },
    { label: "Learning & Competencies", icon: BookOpen },
    { label: "Feedback", icon: ClipboardCheck },
    { label: "Badges", icon: Award },
    { label: "Upwork", icon: BriefcaseBusiness },
  ];

  const adminNav: { label: View; icon: typeof LayoutDashboard }[] = [
    { label: "Admin Dashboard", icon: ShieldCheck },
    { label: "Member Management", icon: Users },
    { label: "My Workspace", icon: LayoutDashboard },
    { label: "Learning & Competencies", icon: BookOpen },
    { label: "AI Review", icon: ShieldCheck },
    { label: "Feedback", icon: ClipboardCheck },
    { label: "Badges", icon: Award },
    { label: "Upwork", icon: BriefcaseBusiness },
  ];

  const trainerNav: { label: View; icon: typeof LayoutDashboard }[] = [
    { label: "My Workspace", icon: LayoutDashboard },
    { label: "AI Review", icon: ShieldCheck },
    { label: "Learning & Competencies", icon: BookOpen },
    { label: "Feedback", icon: ClipboardCheck },
    { label: "Badges", icon: Award },
    { label: "Upwork", icon: BriefcaseBusiness },
  ];

  const nav = profile?.role === "ADMIN"
    ? adminNav
    : profile?.role === "TRAINER"
      ? trainerNav
      : learnerNav;

  const openLearningLesson = async (lesson: LearningLesson) => {
    setLessonActionLoading(true);
    setLessonActionError(null);

    try {
      const canPreviewWithoutEnrolment =
        profile?.role === "ADMIN" || profile?.role === "TRAINER";

      if (!canPreviewWithoutEnrolment) {
        await startLearningLesson(lesson.id);
        await loadLearningOverview();
      }

      setSelectedLearningLessonId(lesson.id);
      setActiveView("Course lessons");
    } catch (error) {
      setLessonActionError(
        error instanceof Error
          ? error.message
          : "Could not open this lesson.",
      );
    } finally {
      setLessonActionLoading(false);
    }
  };

  const completeLearningLessonAction = async (lessonId: string) => {
    setLessonActionLoading(true);
    setLessonActionError(null);

    try {
      await completeLearningLesson(lessonId);
      await loadLearningOverview();
    } catch (error) {
      setLessonActionError(
        error instanceof Error
          ? error.message
          : "Could not complete this lesson.",
      );
    } finally {
      setLessonActionLoading(false);
    }
  };

  const changeView = (view: View) => {
    setActiveView(view);
    setSelectedLearningLessonId(null);
    setLessonActionError(null);
    setMobileMenuOpen(false);
    setProfileMenuOpen(false);
    setNotificationsOpen(false);
  };

    useEffect(() => {
      if (profile?.role === "ADMIN") {
        setActiveView("Admin Dashboard");
      }
    }, [profile?.role]);

    if (loading) {
    return (
      <main className="auth-page">
        <section className="auth-card">
          <p className="eyebrow">GEEKHUB SKILLS LAB</p>
          <h1>Loading your workspace…</h1>
          <p>Please wait while we verify your member access.</p>
        </section>
      </main>
    );
  }

  if (isPasswordRecovery && session) {
    return <PasswordRecoveryScreen />;
  }

  if (!session) {
    return <AuthScreen />;
  }

  if (error || !profile) {
    return (
      <main className="auth-page">
        <section className="auth-card">
          <p className="eyebrow">ACCOUNT VERIFICATION</p>
          <h1>We couldn't load your profile</h1>
          <p>
            Your sign-in was successful, but we couldn't verify your member
            profile. Please try again or sign out.
          </p>
          <button className="auth-submit" onClick={() => void refreshProfile()}>
            Try again
          </button>
          <button className="secondary-button full-button" onClick={() => void signOut()}>
            Sign out
          </button>
        </section>
      </main>
    );
  }

    if (profile.status === "INVITED") {
    return <OnboardingScreen />;
  }

  if (profile.status === "SUSPENDED") {
    return (
      <main className="auth-page">
        <section className="auth-card">
          <p className="eyebrow">MEMBERSHIP STATUS</p>
          <h1>Access temporarily suspended</h1>
          <p>
            Your GeekHub Skills Lab access is currently suspended.
            Please contact a GeekHub administrator for assistance.
          </p>
          <button
            className="auth-submit"
            onClick={() => void signOut()}
          >
            Sign out
          </button>
        </section>
      </main>
    );
  }

  if (profile.status !== "ACTIVE") {
    return (
      <main className="auth-page">
        <section className="auth-card">
          <p className="eyebrow">MEMBERSHIP STATUS</p>
          <h1>Access unavailable</h1>
          <p>
            We couldn't verify your membership status.
            Please contact a GeekHub administrator.
          </p>
          <button
            className="auth-submit"
            onClick={() => void signOut()}
          >
            Sign out
          </button>
        </section>
      </main>
    );
  }

  return (
    <div className="app-shell">
      <aside className={`sidebar ${mobileMenuOpen ? "sidebar-open" : ""}`}>
        <div className="brand">
          <div className="brand-mark">G</div>
          <div>
            <strong>GeekHub</strong>
            <span>SKILLS LAB</span>
          </div>
        </div>
        <div className="workspace-label">
          {profile.role === "ADMIN" ? "ADMINISTRATION" : profile.role === "TRAINER" ? "TRAINER WORKSPACE" : "LEARNING WORKSPACE"}
        </div>
        <nav className="main-nav" aria-label="Main navigation">
          {nav.map(({ label, icon: Icon }) => (
            <button
              key={label}
              className={`nav-link ${activeView === label ? "active" : ""}`}
              onClick={() => changeView(label)}
            >
              <Icon size={18} />
              <span>{label}</span>
              {label === "Assessments" && <span className="nav-count">1</span>}
            </button>
          ))}
        </nav>
        <div className="sidebar-bottom">
          <div className="help-card">
            <LifeBuoy size={18} />
            <strong>Need help?</strong>
            <p>
              Contact your training manager for support with your learning path.
            </p>
          </div>
          <div className="profile-mini">
            <div className="avatar">
              {profile.display_name.trim().charAt(0).toUpperCase()}
            </div>
            <div className="profile-mini-text">
              <strong>{profile.display_name}</strong>
              <span>GeekHub member</span>
            </div>
            <LockKeyhole size={15} />
          </div>
        </div>
      </aside>

      <main className="main-panel">

        <header className="topbar">
          <button
            className="mobile-menu-button"
            aria-label="Toggle navigation"
            onClick={() => setMobileMenuOpen((v) => !v)}
          >
            <Menu size={20} />
          </button>

          <div className="breadcrumb">
            Skills Lab <span>/</span> {selectedLearningLessonId ? "Lesson" : activeView}
          </div>

          <div className="topbar-actions">
            <span className="private-label">
              <LockKeyhole size={13} /> Private team academy
            </span>

            <div className="profile-menu-wrapper" ref={profileMenuRef}>
              <button
                className="profile-menu-trigger"
                type="button"
                aria-label="Open profile menu"
                aria-expanded={profileMenuOpen}
                onClick={() => {
                  setProfileMenuOpen((open) => !open);
                  setNotificationsOpen(false);
                }}
              >
                <div className="avatar avatar-small">
                  {profile.display_name.trim().charAt(0).toUpperCase()}
                </div>
                <ChevronRight
                  size={14}
                  className={profileMenuOpen ? "profile-menu-chevron open" : "profile-menu-chevron"}
                />
              </button>

              {profileMenuOpen && (
                <div className="profile-dropdown">
                  <div className="profile-dropdown-heading">
                    <strong>{profile.display_name}</strong>
                    <span>{profile.email}</span>
                    <small>GeekHub Skills Lab</small>
                  </div>

                  <button
                    className="profile-dropdown-item"
                    type="button"
                    onClick={() => setNotificationsOpen((open) => !open)}
                  >
                    <span>
                      <Bell size={16} />
                      Notifications
                    </span>
                    <ChevronRight
                      size={14}
                      className={notificationsOpen ? "profile-menu-chevron open" : "profile-menu-chevron"}
                    />
                  </button>

                  {notificationsOpen && (
                    <div className="profile-notification-content">
                      <strong>You're all caught up.</strong>
                      <p>
                        Important updates, assignment reminders and trainer
                        feedback will appear here.
                      </p>
                    </div>
                  )}

                  <div className="profile-dropdown-divider" />

                  <button
                    className="profile-dropdown-item sign-out-item"
                    type="button"
                    onClick={() => void signOut()}
                  >
                    <span>
                      <LogOut size={16} />
                      Sign out
                    </span>
                  </button>
                </div>
              )}
            </div>
          </div>
        </header>

        <div className="content">
          {selectedLearningLessonId ? (
            (() => {
              const lesson = learningOverview?.lessons.find(
                (item) => item.id === selectedLearningLessonId,
              );
              const lessonProgress = learningOverview?.progress.find(
                (item) => item.lesson_id === selectedLearningLessonId,
              );
              const completedInDatabase = lessonProgress?.status === "COMPLETED";

              if (!lesson) {
                return (
                  <div className="panel empty-state">
                    This lesson is no longer available. Return to your learning pathways.
                    <button
                      className="secondary-button"
                      onClick={() => setSelectedLearningLessonId(null)}
                    >
                      Back to lessons
                    </button>
                  </div>
                );
              }

              return (
                <LessonView
                  lesson={lesson}
                  completed={completedInDatabase}
                  canComplete={profile.role === "LEARNER"}
                  loading={lessonActionLoading}
                  error={lessonActionError}
                  onBack={() => {
                    setSelectedLearningLessonId(null);
                    setLessonActionError(null);
                  }}
                  onComplete={() => void completeLearningLessonAction(lesson.id)}
                />
              );
            })()
          ) : (
            <>
              <div className="welcome-row">
                <div>
                  <div className="eyebrow">
                    <Sparkles size={14} /> YOUR PROFESSIONAL DEVELOPMENT
                  </div>
                  <h1>
                    {activeView === "My Workspace"
                      ? "Welcome to Skills Lab"
                      : activeView}
                  </h1>
                  <p className="subheading">
                    {activeView === "My Workspace"
                      ? "Your learning, assessments and professional growth — all in one place."
                      : activeView === "Learning Administration"
                        ? "Manage pathways, learning content and competency oversight across GeekHub."
                        : `Your personal ${activeView.toLowerCase()} workspace.`}
                  </p>
                </div>
                {activeView !== "Learning Administration" && (
                  <div className="date-chip">
                  <LockKeyhole size={14} /> Prototype · Demo data
                </div>
                )}
              </div>
              {activeView === "My Workspace" && (
  <section className="dashboard-grid">
    <div className="panel learning-panel">
      <div className="eyebrow">YOUR MEMBER WORKSPACE</div>
      <h2>Welcome, {profile.display_name}</h2>
      <p>
        Your personal space for learning, assignments, feedback and
        professional development at GeekHub.
      </p>
      <button
        className="primary-button"
        onClick={() => changeView("Learning & Competencies")}
      >
        Continue to Learning & Competencies
        <ArrowRight size={15} />
      </button>
    </div>
    <div className="panel next-panel">
  <div className="eyebrow">YOUR PROFESSIONAL GROWTH</div>
  <h2>Your achievement snapshot</h2>
  <p>
    Track your completed learning, demonstrated skills and
    recognised achievements at GeekHub.
  </p>

  <div className="stats-grid">
    <StatCard
      icon={<BookOpen />}
      label="Courses completed"
      value="0"
      detail="Verified course completions"
    />
    <StatCard
      icon={<ClipboardCheck />}
      label="Assessments passed"
      value="0"
      detail="Formal assessments passed"
    />
        <StatCard
          icon={<CheckCircle2 />}
          label="Assignments approved"
          value="0"
          detail="Trainer-reviewed work"
        />
        <StatCard
          icon={<Award />}
          label="Badges earned"
          value="0"
          detail="Verified competencies"
        />
      </div>

      <button
        className="text-button"
        onClick={() => changeView("Learning & Competencies")}
      >
        Explore learning pathways <ChevronRight size={15} />
      </button>
    </div>
  </section>
)}

              {activeView === "Admin Dashboard" && (
                <section className="dashboard-grid">
                  <div className="panel learning-panel">
                    <div className="eyebrow">GEEKHUB SKILLS LAB · ADMINISTRATION</div>
                    <h2>Welcome, {profile.display_name}</h2>
                    <p>
                      Your administration workspace for coordinating learning,
                      supporting members and overseeing professional development
                      across GeekHub.
                    </p>
                    <div className="role-indicator">
                      <ShieldCheck size={16} />
                      Administrator
                    </div>
                  </div>

                  <div className="panel next-panel">
                    <div className="eyebrow">ADMINISTRATION MODULES</div>
                    <h2>Manage the Skills Lab</h2>
                    <p>
                      These are the areas we will progressively build into the
                      administration workspace.
                    </p>

                    <div className="stats-grid">
                      <button
                        type="button"
                        className="stat-card-button"
                        onClick={() => changeView("Member Management")}
                      >
                        <StatCard
                          icon={<Users />}
                          label="Member management"
                          value="Open directory"
                          detail="Profiles, roles and member status"
                        />
                      </button>
                      <button
                        type="button"
                        className="stat-card-button"
                        onClick={() => changeView("Learning Administration")}
                      >
                        <StatCard
                        icon={<BookOpen />}
                        label="Learning oversight"
                        value="Open workspace"
                        detail="Learning pathways and competencies"
                      />
                      </button>
                      <button
                        type="button"
                        className="stat-card-button"
                        onClick={() => changeView("Assignment Management")}
                      >
                        <StatCard
                          icon={<ClipboardCheck />}
                          label="Assignments"
                          value="Open workspace"
                          detail="Allocation, submissions and review"
                        />
                      </button>
                      <StatCard
                        icon={<MessageSquare />}
                        label="Feedback"
                        value="Coming next"
                        detail="Trainer feedback and assessments"
                      />
                    </div>
                  </div>

                  <div className="panel learning-panel">
                    <div className="eyebrow">QUICK ACCESS</div>
                    <h2>Visit your learner workspace</h2>
                    <p>
                      Administrators can also access the same learning
                      environment available to GeekHub members.
                    </p>
                    <button
                      className="primary-button"
                      onClick={() => changeView("My Workspace")}
                    >
                      Open My Workspace
                      <ArrowRight size={15} />
                    </button>
                  </div>
                </section>
              )}

              {activeView === "Member Management" &&
                profile?.role === "ADMIN" && (
                  <MemberManagement
                    onBack={() => changeView("Admin Dashboard")}
                  />
                )}

              {activeView === "Assignment Management" &&
                profile?.role === "ADMIN" && (
                  <AssignmentManagement
                    onBack={() => changeView("Admin Dashboard")}
                  />
                )}

              {activeView === "Learning Administration" &&
                profile?.role === "ADMIN" && (
                  <LearningAdministrationView
                    data={learningAdministration}
                    loading={learningAdministrationLoading}
                    error={learningAdministrationError}
                    onRetry={loadLearningAdministration}
                    onBack={() => changeView("Admin Dashboard")}
                  />
                )}

              {activeView === "AI Review" && (profile?.role === "ADMIN" || profile?.role === "TRAINER") && (
                <AiReviewWorkspace isAdmin={profile.role === "ADMIN"} onBack={() => changeView(profile.role === "ADMIN" ? "Admin Dashboard" : "My Workspace")} />
              )}

              {activeView === "Learning & Competencies" && (
                <Overview
                  learningOverview={learningOverview}
                  learningLoading={learningLoading}
                  learningError={learningError}
                  onRetryLearning={loadLearningOverview}
                  onOpenSalesSupport={() => changeView("Sales Support")}
                  onOpenDepartment={() => changeView("Department")}
                  onOpenSpeciality={() => changeView("Speciality")}
                  onOpenLearning={() => changeView("Course lessons")}
                />
              )}

              {activeView === "Department" && (
                <DepartmentView
                  onBack={() => changeView("Learning & Competencies")}
                />
              )}

              {activeView === "Speciality" && (
                <SpecialityView
                  onBack={() => changeView("Learning & Competencies")}
                  isStaceyPilot={session?.user.id === "d981ee16-7385-45d2-932d-21d451ed8d83"}
                />
              )}

              {activeView === "Sales Support" && (
                <SalesSupportView
                  progress={progress}
                  enrolledLessonCount={enrolledLessonCount}
                  submittedCount={submittedAssignments.length}
                  onOpenLessons={() => changeView("Course lessons")}
                  onOpenFlashcards={() => changeView("Flashcards")}
                  onOpenAssessment={() => changeView("Assessments")}
                  onOpenAssignments={() => changeView("My assignments")}
                />
              )}

              {activeView === "Course lessons" && (
                <>
                  <BackToSalesSupport
                    onBack={() => changeView("Sales Support")}
                  />
                  <FormalAssessmentPanel />
                  <LearningView
                    learningOverview={learningOverview}
                    loading={learningLoading}
                    error={learningError}
                    searchTerm={searchTerm}
                    setSearchTerm={setSearchTerm}
                    onRetry={() => void loadLearningOverview()}
                    onOpenLesson={openLearningLesson}
                    canPreview={
                      profile.role === "ADMIN" || profile.role === "TRAINER"
                    }
                    actionLoading={lessonActionLoading}
                    actionError={lessonActionError}
                  />
                </>
              )}

              {activeView === "Assessments" && (
                <>
                  <BackToSalesSupport
                    onBack={() => changeView("Sales Support")}
                  />
                  <AssessmentView
                    answers={quizAnswers}
                    setAnswers={setQuizAnswers}
                    submitted={quizSubmitted}
                    setSubmitted={setQuizSubmitted}
                    score={score}
                  />
                </>
              )}

              {activeView === "Flashcards" && (
                <>
                  <BackToSalesSupport
                    onBack={() => changeView("Sales Support")}
                  />
                  <FlashcardView
                    index={cardIndex}
                    setIndex={setCardIndex}
                    flipped={flipped}
                    setFlipped={setFlipped}
                  />
                </>
              )}

              {activeView === "My assignments" && (
                <>
                  <BackToSalesSupport
                    onBack={() => changeView("Sales Support")}
                  />
                  <AssignmentsView
                    open={assignmentOpen}
                    setOpen={setAssignmentOpen}
                    text={submissionText}
                    setText={setSubmissionText}
                    submitted={submittedAssignments}
                    onSubmit={() => {
                      if (assignmentOpen !== null && submissionText.trim()) {
                        setSubmittedAssignments((prev) => [
                          ...new Set([...prev, assignmentOpen]),
                        ]);
                        setAssignmentOpen(null);
                        setSubmissionText("");
                      }
                    }}
                  />
                </>
              )}

              {activeView === "Feedback" && (
                <FeedbackView
                  quizSubmitted={quizSubmitted}
                  score={score}
                  questionCount={questions.length}
                  submittedAssignments={submittedAssignments}
                />
              )}

              {activeView === "Badges" && <BadgesView progress={progress} />}
            </>
          )}
          <footer className="footer-note">
            <span>GeekHub Skills Lab</span>
            <span>Private team learning platform · Interactive prototype</span>
          </footer>
        </div>
      </main>
    </div>
  );
}


function DepartmentView({ onBack }: { onBack: () => void }) {
  const trainingUrl =
    "https://app.notion.com/p/Training-3932eb9d32088097875de426c60e804d";
  const assessmentUrl =
    "https://app.notion.com/p/GeekHub-Skills-Lab-Candidate-Assessment-Pack-3fe2eb9d320881b9be41d2d053866ec2";
  const baselineUrl =
    "https://app.notion.com/p/GeekHub-Skills-Lab-Five-Day-Baseline-Department-Delivery-3fe2eb9d320881229e87fde3558299a2";
  const operationsUrl =
    "https://app.notion.com/p/3932eb9d32088051aaf1ec45beba34d5";
  const sopUrl =
    "https://app.notion.com/p/3932eb9d3208809ca323e67038e18378";

  const departments = [
    {
      name: "Lead Generation",
      purpose:
        "Identify and develop potential customers and partnership opportunities.",
      responsibilities: [
        "Identify potential clients and partners.",
        "Build and maintain prospect lists.",
        "Research decision-makers and contact information.",
        "Support organised prospect acquisition.",
      ],
      resources: [
        { label: "Training", url: trainingUrl },
        { label: "Five-Day Baseline & Department Delivery", url: baselineUrl },
      ],
    },
    {
      name: "Market Research",
      purpose:
        "Gather and analyse information that helps businesses make informed decisions.",
      responsibilities: [
        "Research markets, industries and competitors.",
        "Verify information using credible sources.",
        "Identify trends and business opportunities.",
        "Prepare clear research findings and reports.",
      ],
      resources: [
        { label: "Five-Day Baseline & Department Delivery", url: baselineUrl },
        { label: "Training", url: trainingUrl },
      ],
    },
    {
      name: "Virtual Assistance",
      purpose:
        "Provide dependable remote administrative and operational support.",
      responsibilities: [
        "Support calendars, scheduling and correspondence.",
        "Organise digital records and documents.",
        "Assist with administrative workflows.",
        "Support day-to-day business operations.",
      ],
      resources: [
        { label: "Operations", url: operationsUrl },
        { label: "SOP Library", url: sopUrl },
      ],
    },
    {
      name: "Sales Support",
      purpose:
        "Help businesses manage prospects, customer relationships and sales processes.",
      responsibilities: [
        "Support prospect communication and follow-up.",
        "Maintain accurate CRM records.",
        "Track sales activities and campaign progress.",
        "Prepare sales reports and pipeline updates.",
      ],
      resources: [
        { label: "Training", url: trainingUrl },
        { label: "Candidate Assessment Pack", url: assessmentUrl },
        { label: "Five-Day Baseline & Department Delivery", url: baselineUrl },
      ],
    },
    {
      name: "SEO & Website Optimization",
      purpose:
        "Improve website visibility, usability and performance.",
      responsibilities: [
        "Support website content and optimisation.",
        "Improve search engine visibility.",
        "Review website structure and user experience.",
        "Use analytics to identify improvement opportunities.",
      ],
      resources: [
        { label: "Training", url: trainingUrl },
        { label: "Candidate Assessment Pack", url: assessmentUrl },
      ],
    },
    {
      name: "Social Media Management",
      purpose:
        "Help organisations communicate with audiences and strengthen their online presence.",
      responsibilities: [
        "Manage and organise social media content.",
        "Support content planning and publishing.",
        "Monitor audience engagement.",
        "Relate social media activity to organisational objectives.",
      ],
      resources: [
        { label: "Training", url: trainingUrl },
        { label: "Five-Day Baseline & Department Delivery", url: baselineUrl },
      ],
    },
    {
      name: "Automation & Business Support",
      purpose:
        "Improve business processes through practical systems, documentation and automation.",
      responsibilities: [
        "Document business processes and procedures.",
        "Develop and maintain standard operating procedures.",
        "Identify repetitive tasks suitable for automation.",
        "Support the improvement of business workflows.",
      ],
      resources: [
        { label: "Operations", url: operationsUrl },
        { label: "SOP Library", url: sopUrl },
      ],
    },
  ];

  return (
    <section>
      <div className="section-toolbar">
        <div>
          <button className="text-button" onClick={onBack}>
            <ChevronLeft size={15} /> Back to learning pathways
          </button>
          <h2>GeekHub Departments</h2>
          <p>
            Explore the service departments, understand their responsibilities
            and discover the capabilities needed to contribute effectively.
          </p>
        </div>
      </div>

      <div className="dashboard-grid">
        {departments.map((department) => (
          <article className="panel" key={department.name}>
            <div className="panel-heading">
              <h3>{department.name}</h3>
              <span className="tag department">DEPARTMENT</span>
            </div>

            <p>{department.purpose}</p>

            <h4>Key responsibilities</h4>
            <ul>
              {department.responsibilities.map((responsibility) => (
                <li key={responsibility}>{responsibility}</li>
              ))}
            </ul>

            <div className="course-meta">
              <strong>Learning resources</strong>
              <ul>
                {department.resources.map((resource) => (
                  <li key={resource.label}>
                    <a
                      href={resource.url}
                      target="_blank"
                      rel="noopener noreferrer"
                    >
                      {resource.label}
                    </a>
                  </li>
                ))}
              </ul>
            </div>
          </article>
        ))}
      </div>

      <div className="bottom-banner">
        <h3>One GeekHub, shared delivery standards</h3>
        <p>
          Every department is guided by data-driven strategies, reliable
          remote talent, scalable solutions, measurable impact, dedicated
          expertise, quality, reliability and on-time delivery.
        </p>
      </div>
    </section>
  );
}


function SpecialityView({
  onBack,
  isStaceyPilot,
}: {
  onBack: () => void;
  isStaceyPilot: boolean;
}) {

  const developmentAreas = [
    {
      name: "Software Development",
      description:
        "Build practical software engineering skills through programming, application development, testing and system design.",
      skills: [
        "Programming",
        "Frontend and backend development",
        "Testing and debugging",
      ],
      resources: [],
    },
    {
      name: "Research & Data",
      description:
        "Develop the ability to find, verify, organise and interpret information to support sound decisions.",
      skills: [
        "Research methods",
        "Data collection and analysis",
        "Reporting and insights",
      ],
      resources: [],
    },
    {
      name: "Digital Marketing",
      description:
        "Develop skills for building online visibility, reaching audiences and evaluating digital campaigns.",
      skills: [
        "Content strategy",
        "SEO",
        "Social media and analytics",
      ],
      resources: [
        ...(isStaceyPilot
          ? [
              {
                label: "Stacey's Individual Assignment — Notion",
                url: "https://app.notion.com/p/4062eb9d3208819694a7d23da074d742",
              },
              {
                label: "Stacey's Private Assessment Board — Trello",
                url: "https://trello.com/b/XmqtZH7c/geekhub-skills-lab-stacey-individual-assessment",
              },
            ]
          : []),
      ],
    },
    {
      name: "Writing & Communication",
      description:
        "Strengthen professional writing, documentation and communication across different audiences.",
      skills: [
        "Business writing",
        "Documentation",
        "Professional communication",
      ],
      resources: [],
    },
    {
      name: "Business Operations",
      description:
        "Learn to organise business processes, improve workflows and support reliable service delivery.",
      skills: [
        "SOP development",
        "Process documentation",
        "Workflow improvement",
      ],
      resources: [],
    },
    {
      name: "Virtual Support & Administration",
      description:
        "Build the practical skills required to support remote teams and manage administrative workflows.",
      skills: [
        "Organisation",
        "Scheduling and coordination",
        "Digital tools",
      ],
      resources: [],
    },
  ];

  return (
    <section>
      <div className="section-toolbar">
        <div>
          <button className="text-button" onClick={onBack}>
            <ChevronLeft size={15} /> Back to learning pathways
          </button>
          <h2>Individual Speciality Development</h2>
          <p>
            Build professional skills, explore areas of interest and
            demonstrate your growing capabilities through practical work.
          </p>
        </div>
      </div>

      <div className="panel">
        <div className="eyebrow">YOUR PROFESSIONAL GROWTH</div>
        <h3>Your development is a journey</h3>
        <p>
          Your speciality represents an area of professional development.
          It can complement your department, strengthen your existing
          abilities or help you explore a new direction.
        </p>
        <p>
          Your individual learning priorities and assignments are
          provided separately through your authorised training workspace.
        </p>
      </div>

      <div className="dashboard-grid">
        {developmentAreas.map((area) => (
          <article className="panel" key={area.name}>
            <div className="panel-heading">
              <h3>{area.name}</h3>
              <span className="tag">SPECIALITY</span>
            </div>

            <p>{area.description}</p>

            <h4>Skills to explore</h4>
            <ul>
              {area.skills.map((skill) => (
                <li key={skill}>{skill}</li>
              ))}
            </ul>

            <div className="course-meta">
              <strong>Individual assignments & speciality courses</strong>
              {area.resources.length > 0 ? (
                <ul>
                  {area.resources.map((resource) => (
                    <li key={resource.label}>
                      <a
                        href={resource.url}
                        target="_blank"
                        rel="noopener noreferrer"
                      >
                        {resource.label}
                      </a>
                    </li>
                  ))}
                </ul>
              ) : (
                <p>
                  No individual assignment or speciality course has been allocated yet.
                </p>
              )}
            </div>
          </article>
        ))}
      </div>

      <div className="bottom-banner">
        <h3>Learn. Practise. Demonstrate.</h3>
        <p>
          Develop your knowledge, apply it through practical assignments,
          receive feedback and demonstrate competency. Recognition is
          based on verified evidence of your abilities.
        </p>
      </div>
    </section>
  );
}

function Overview({
  learningOverview,
  learningLoading,
  learningError,
  onRetryLearning,
  onOpenSalesSupport,
  onOpenDepartment,
  onOpenSpeciality,
  onOpenLearning,
}: {
  learningOverview: LearningOverview | null;
  learningLoading: boolean;
  learningError: string | null;
  onRetryLearning: () => void;
  onOpenSalesSupport: () => void;
  onOpenDepartment: () => void;
  onOpenSpeciality: () => void;
  onOpenLearning: () => void;
}) {
  return (
    <>
      <section className="stats-grid">
        <StatCard
          icon={<BookOpen />}
          label="Learning categories"
          value="3"
          detail="Core, departmental and specialist"
        />
        <StatCard
          icon={<BriefcaseBusiness />}
          label="Core competency"
          value="1"
          detail="Sales Support & CRM Fundamentals"
        />
        <StatCard
          icon={<ClipboardCheck />}
          label="Learning journey"
          value="5 stages"
          detail="Learn, practise, submit, feedback, demonstrate"
        />
        <StatCard
          icon={<Award />}
          label="Badges"
          value="Verified"
          detail="Awarded after competency assessment"
        />
      </section>

      <section className="dashboard-grid">
        <div className="panel learning-panel">
          <div className="eyebrow">LEARNING & COMPETENCIES</div>
          <h2>Choose your learning pathway</h2>
          <p>
            Develop the knowledge and practical capabilities needed to
            contribute confidently at GeekHub.
          </p>

          <button
            className="course-card course-card-button"
            onClick={onOpenSalesSupport}
          >
            <div className="course-icon teal-icon">
              <BriefcaseBusiness size={21} />
            </div>
            <div className="course-content">
              <div className="course-meta">
                <span className="tag mandatory">MANDATORY CORE</span>
                <span>All team members</span>
              </div>
              <h3>Sales Support</h3>
              <p>
                Learn CRM fundamentals, prospecting, lead qualification,
                outreach, follow-up and sales support.
              </p>
            </div>
            <ChevronRight className="course-arrow" size={19} />
          </button>

          <button
            className="course-card course-card-button"
            onClick={onOpenDepartment}
          >
            <div className="course-icon purple-icon">
              <GraduationCap size={21} />
            </div>
            <div className="course-content">
              <div className="course-meta">
                <span className="tag department">DEPARTMENTAL</span>
                <span>Role-specific</span>
              </div>
              <h3>Department</h3>
              <p>
                Access departmental onboarding, baseline assessments
                and role-specific learning.
              </p>
            </div>
            <ChevronRight className="course-arrow" size={19} />
          </button>

          <button
            className="course-card course-card-button"
            onClick={onOpenSpeciality}
          >
            <div className="course-icon">
              <Star size={21} />
            </div>
            <div className="course-content">
              <div className="course-meta">
                <span className="tag">INDIVIDUAL DEVELOPMENT</span>
                <span>Personal growth</span>
              </div>
              <h3>Speciality</h3>
              <p>
                Build specialist skills and complete individual
                development assignments.
              </p>
            </div>
            <ChevronRight className="course-arrow" size={19} />
          </button>
        </div>

        <div className="right-column">
          <div className="panel next-panel">
            <div className="eyebrow">YOUR LEARNING JOURNEY</div>
            <h2>From learning to demonstrated capability</h2>

            {[
              "Learn the concepts",
              "Practise the skills",
              "Submit your work",
              "Receive trainer feedback",
              "Demonstrate competency",
            ].map((step, index) => (
              <div className="next-step" key={step}>
                <div className="step-icon">
                  <span>{index + 1}</span>
                </div>
                <div>
                  <strong>{step}</strong>
                </div>
              </div>
            ))}
          </div>

          <div className="panel recognition-panel">
            <div className="recognition-icon">
              <ShieldCheck size={22} />
            </div>
            <div>
              <h3>Competency earns recognition</h3>
              <p>
                Badges are awarded after an authorised review confirms
                that you can demonstrate the required skills.
              </p>
            </div>
          </div>
        </div>
      </section>


      <section className="panel" aria-labelledby="published-pathways-heading">
        <div className="eyebrow">YOUR LEARNING LIBRARY</div>
        <h2 id="published-pathways-heading">Published learning pathways</h2>
        <p>
          Pathways available to you through GeekHub Skills Lab.
        </p>

        {learningLoading ? (
          <p>Loading published pathways...</p>
        ) : learningError ? (
          <div role="alert">
            <p>{learningError}</p>
            <button type="button" onClick={onRetryLearning}>
              Retry
            </button>
          </div>
        ) : !learningOverview || learningOverview.pathways.length === 0 ? (
          <p>
            No published learning pathways are available to you yet.
            Shared, departmental and speciality pathways will appear here
            when they are published and made available.
          </p>
        ) : (
          <div className="pathway-list">
            {learningOverview.pathways.map((pathway) => {
              const modules = learningOverview.modules.filter(
                (module) => module.pathway_id === pathway.id,
              );
              const moduleIds = new Set(modules.map((module) => module.id));
              const pathwayLessons = learningOverview.lessons.filter(
                (lesson) => moduleIds.has(lesson.module_id),
              );

              const enrolment =
                learningOverview.enrolments.find(
                  (item) =>
                    item.pathway_id === pathway.id &&
                    item.status === "ACTIVE",
                ) ??
                learningOverview.enrolments.find(
                  (item) =>
                    item.pathway_id === pathway.id &&
                    item.status === "COMPLETED",
                );

              const completedCount = pathwayLessons.filter((lesson) =>
                learningOverview.progress.some(
                  (item) =>
                    item.lesson_id === lesson.id &&
                    item.status === "COMPLETED",
                ),
              ).length;

              return (
                <button
                  type="button"
                  className="course-card course-card-button"
                  key={pathway.id}
                  onClick={onOpenLearning}
                >
                  <div className="course-content">
                    <div className="course-meta">
                      <span className="tag">{pathway.pathway_type}</span>
                      <span>
                        {enrolment?.status === "COMPLETED"
                          ? "COMPLETED"
                          : enrolment?.status === "ACTIVE"
                            ? "ENROLLED"
                            : "AVAILABLE"}
                      </span>
                    </div>
                    <h3>{pathway.title}</h3>
                    {pathway.description && <p>{pathway.description}</p>}
                    <p>
                      {modules.length} {modules.length === 1 ? "module" : "modules"}
                      {" · "}
                      {pathwayLessons.length}{" "}
                      {pathwayLessons.length === 1 ? "lesson" : "lessons"}
                    </p>
                    {enrolment && (
                      <p>
                        Progress: {completedCount} of {pathwayLessons.length} lessons completed
                      </p>
                    )}
                    {pathwayLessons.length === 0 && (
                      <p>Learning content has not been added to this pathway yet.</p>
                    )}
                  </div>
                </button>
              );
            })}
          </div>
        )}
      </section>

      <section className="bottom-banner">
        <div className="banner-icon">
          <Target size={20} />
        </div>
        <div>
          <strong>
            Learn together. Demonstrate capability. Grow professionally.
          </strong>
          <p>
            GeekHub Skills Lab connects learning with the work we deliver
            every day.
          </p>
        </div>
        <span className="banner-motto">RESEARCH. REACH. RESULTS.</span>
      </section>
    </>
  );
}


function SalesSupportView({
  progress,
  enrolledLessonCount,
  submittedCount,
  onOpenLessons,
  onOpenFlashcards,
  onOpenAssessment,
  onOpenAssignments,
}: {
  progress: number;
  enrolledLessonCount: number;
  submittedCount: number;
  onOpenLessons: () => void;
  onOpenFlashcards: () => void;
  onOpenAssessment: () => void;
  onOpenAssignments: () => void;
}) {
  return (
    <>
      <section className="panel course-overview">
        <div className="course-overview-top">
          <div>
            <span className="tag mandatory">MANDATORY CORE COMPETENCY</span>
            <h2>Sales Support &amp; CRM Fundamentals</h2>
            <p>
              A shared competency for every GeekHub team member.
              Learn how to research prospects, qualify opportunities,
              manage CRM records, conduct outreach and support sales.
            </p>
          </div>
          <div className="course-progress-ring">
            <strong>{progress}%</strong>
            <span>lessons complete</span>
          </div>
        </div>

        <div className="progress-track large-track">
          <div
            className="progress-fill"
            style={{ width: `${progress}%` }}
          />
        </div>

        <div className="progress-caption">
          <span>Learning progress</span>
          <span>{enrolledLessonCount} enrolled lessons</span>
        </div>
      </section>

      <section className="section-toolbar">
        <div>
          <h2>Your competency journey</h2>
          <p>
            Work through each stage to build and demonstrate your capability.
          </p>
        </div>
      </section>

      <section className="dashboard-grid">
        <button
          className="course-card course-card-button"
          onClick={onOpenLessons}
        >
          <div className="course-icon teal-icon">
            <BookOpen size={21} />
          </div>
          <div className="course-content">
            <div className="course-meta">
              <span className="tag mandatory">LEARN</span>
              <span>5 lessons</span>
            </div>
            <h3>Course lessons</h3>
            <p>
              Study CRM fundamentals, prospect research,
              qualification, outreach and follow-up.
            </p>
          </div>
          <ChevronRight className="course-arrow" size={19} />
        </button>

        <button
          className="course-card course-card-button"
          onClick={onOpenFlashcards}
        >
          <div className="course-icon purple-icon">
            <RotateCw size={21} />
          </div>
          <div className="course-content">
            <div className="course-meta">
              <span className="tag department">PRACTISE</span>
              <span>Knowledge review</span>
            </div>
            <h3>Flashcards</h3>
            <p>
              Reinforce key concepts and test your recall
              as you progress through the course.
            </p>
          </div>
          <ChevronRight className="course-arrow" size={19} />
        </button>

        <button
          className="course-card course-card-button"
          onClick={onOpenAssignments}
        >
          <div className="course-icon teal-icon">
            <BriefcaseBusiness size={21} />
          </div>
          <div className="course-content">
            <div className="course-meta">
              <span className="tag mandatory">SUBMIT</span>
              <span>{submittedCount} of 5 demo submissions</span>
            </div>
            <h3>Practical assignments</h3>
            <p>
              Apply your learning through practical sales-support
              and CRM tasks.
            </p>
          </div>
          <ChevronRight className="course-arrow" size={19} />
        </button>

        <button
          className="course-card course-card-button"
          onClick={onOpenAssessment}
        >
          <div className="course-icon purple-icon">
            <ClipboardCheck size={21} />
          </div>
          <div className="course-content">
            <div className="course-meta">
              <span className="tag department">CHECK UNDERSTANDING</span>
              <span>Formative practice</span>
            </div>
            <h3>Knowledge check</h3>
            <p>
              Answer the sample questions, review explanations
              and identify topics that need more attention.
            </p>
          </div>
          <ChevronRight className="course-arrow" size={19} />
        </button>
      </section>

      <section className="panel">
        <div className="eyebrow">COMPETENCY FRAMEWORK</div>
        <h2>From learning to demonstrated capability</h2>
        <p>
          Completing lessons and practice activities is only part
          of the journey. Your competency must be demonstrated
          through practical work and reviewed by an authorised trainer.
        </p>

        <div className="progress-caption">
          <span>1. Learn</span>
          <span>2. Practise</span>
          <span>3. Submit</span>
          <span>4. Receive feedback</span>
          <span>5. Demonstrate competency</span>
        </div>

        <p className="muted-copy">
          The Sales Support badge is awarded only after the required
          competency evidence has been assessed and verified.
        </p>
      </section>
    </>
  );
}

function BackToSalesSupport({
  onBack,
}: {
  onBack: () => void;
}) {
  return (
    <button className="back-button" onClick={onBack}>
      <ChevronLeft size={16} />
      Back to Sales Support
    </button>
  );
}

function LearningView({
  learningOverview,
  loading,
  error,
  searchTerm,
  setSearchTerm,
  onRetry,
  onOpenLesson,
  canPreview,
  actionLoading,
  actionError,
}: {
  learningOverview: LearningOverview | null;
  loading: boolean;
  error: string | null;
  searchTerm: string;
  setSearchTerm: (value: string) => void;
  onRetry: () => void;
  onOpenLesson: (lesson: LearningLesson) => void;
  canPreview: boolean;
  actionLoading: boolean;
  actionError: string | null;
}) {
  const pathways = learningOverview?.pathways ?? [];
  const modules = learningOverview?.modules ?? [];
  const lessons = learningOverview?.lessons ?? [];
  const enrolments = learningOverview?.enrolments ?? [];
  const progress = learningOverview?.progress ?? [];

  const filteredPathways = pathways
    .map((pathway) => {
      const pathwayModules = modules
        .filter((module) => module.pathway_id === pathway.id)
        .map((module) => ({
          ...module,
          lessons: lessons
            .filter((lesson) => lesson.module_id === module.id)
            .filter(
              (lesson) =>
                lesson.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
                (lesson.summary ?? "")
                  .toLowerCase()
                  .includes(searchTerm.toLowerCase()),
            )
            .sort((a, b) => a.position - b.position),
        }));

      return {
        ...pathway,
        modules: pathwayModules,
        lessons: pathwayModules.flatMap((module) => module.lessons),
      };
    })
    .filter(
      (pathway) =>
        pathway.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
        pathway.lessons.length > 0,
    );

  const completedCount = progress.filter(
    (item) => item.status === "COMPLETED",
  ).length;

  const totalLessons = lessons.length;
  const completionPercentage =
    totalLessons > 0
      ? Math.round((completedCount / totalLessons) * 100)
      : 0;

  return (
    <>
      <div className="panel course-overview">
        <div className="course-overview-top">
          <div>
            <span className="tag mandatory">YOUR LEARNING</span>
            <h2>Learning pathways</h2>
            <p>
              Explore published learning pathways, study their lessons and
              track your progress.
            </p>
          </div>
          <div className="course-progress-ring">
            <strong>{completionPercentage}%</strong>
            <span>complete</span>
          </div>
        </div>
        <div className="progress-track large-track">
          <div
            className="progress-fill"
            style={{ width: `${completionPercentage}%` }}
          />
        </div>
        <div className="progress-caption">
          <span>
            {completedCount} of {totalLessons} lessons completed
          </span>
          <span>Self-paced learning</span>
        </div>
      </div>

      <div className="section-toolbar">
        <div>
          <h2>Published pathways</h2>
          <p>Choose an enrolled pathway to open its lessons.</p>
        </div>
        <div className="search-field">
          <Search size={16} />
          <input
            aria-label="Search learning pathways and lessons"
            placeholder="Search pathways and lessons"
            value={searchTerm}
            onChange={(event) => setSearchTerm(event.target.value)}
          />
        </div>
      </div>

      {loading ? (
        <div className="panel empty-state">Loading your learning pathways...</div>
      ) : error ? (
        <div className="panel empty-state" role="alert">
          <p>{error}</p>
          <button className="secondary-button" onClick={onRetry}>
            <RotateCw size={15} /> Retry
          </button>
        </div>
      ) : filteredPathways.length === 0 ? (
        <div className="panel empty-state">
          {pathways.length === 0
            ? "No published learning pathways are currently available."
            : "No pathways or lessons match your search."}
        </div>
      ) : (
        <div className="lesson-list">
          {filteredPathways.map((pathway) => {
            const enrolment = enrolments.find(
              (item) => item.pathway_id === pathway.id,
            );
            const isEnrolled = enrolment?.status === "ACTIVE";
            const isPathwayCompleted = enrolment?.status === "COMPLETED";

            const pathwayCompleted = pathway.lessons.filter((lesson) =>
              progress.some(
                (item) =>
                  item.lesson_id === lesson.id && item.status === "COMPLETED",
              ),
            ).length;

            return (
              <section className="panel" key={pathway.id}>
                <div className="course-overview-top">
                  <div>
                    <span className="tag mandatory">
                      {pathway.pathway_type}
                    </span>
                    <h2>{pathway.title}</h2>
                    {pathway.description && <p>{pathway.description}</p>}
                  </div>
                  <div className="lesson-duration">
                    {isPathwayCompleted
                      ? "Pathway completed"
                      : isEnrolled
                        ? "Enrolled"
                        : canPreview
                        ? "Preview access"
                        : "Not enrolled"}
                  </div>
                </div>

                <p className="progress-caption">
                  Progress: {pathwayCompleted} of {pathway.lessons.length}{" "}
                  lessons completed
                </p>

                {pathway.modules.map((module) => (
                  <div key={module.id}>
                    <h3>{module.title}</h3>
                    {module.summary && <p>{module.summary}</p>}

                    {module.lessons.map((lesson) => {
                      const lessonProgress = progress.find(
                        (item) => item.lesson_id === lesson.id,
                      );
                      const isCompleted =
                        lessonProgress?.status === "COMPLETED";

                      return (
                        <button
                          className="lesson-row"
                          key={lesson.id}
                          disabled={(!isEnrolled && !canPreview) || actionLoading}
                          onClick={() => onOpenLesson(lesson)}
                        >
                          <span
                            className={`lesson-number ${isCompleted ? "done" : ""}`}
                          >
                            {isCompleted ? (
                              <Check size={17} />
                            ) : (
                              String(lesson.position).padStart(2, "0")
                            )}
                          </span>
                          <span className="lesson-info">
                            <strong>{lesson.title}</strong>
                            <span>{lesson.summary ?? "No summary available."}</span>
                          </span>
                          <span className="lesson-duration">
                            {lesson.duration_minutes
                              ? `${lesson.duration_minutes} min`
                              : "Self-paced"}
                          </span>
                          <ChevronRight size={18} />
                        </button>
                      );
                    })}

                    {module.lessons.length === 0 && (
                      <p className="muted-copy">
                        No lessons match your search in this module.
                      </p>
                    )}
                  </div>
                ))}

                {pathway.modules.length === 0 && (
                  <p className="muted-copy">
                    No modules have been published in this pathway yet.
                  </p>
                )}
              </section>
            );
          })}
        </div>
      )}

      {actionError && (
        <div className="empty-state" role="alert">
          {actionError}
        </div>
      )}

      {actionLoading && (
        <p className="muted-copy">Opening lesson and recording your progress...</p>
      )}
    </>
  );
}

function LessonView({
  lesson,
  completed,
  canComplete,
  loading,
  error,
  onBack,
  onComplete,
}: {
  lesson: LearningLesson;
  completed: boolean;
  canComplete: boolean;
  loading: boolean;
  error: string | null;
  onBack: () => void;
  onComplete: () => void;
}) {
  return (
    <div className="lesson-page">
      <button className="back-button" onClick={onBack}>
        <ChevronLeft size={16} /> Back to lessons
      </button>

      <div className="lesson-heading">
        <span className="tag mandatory">LEARNING LESSON</span>
        <h1>{lesson.title}</h1>
        {lesson.summary && <p>{lesson.summary}</p>}
        <span className="lesson-duration">
          <Clock3 size={14} />
          {lesson.duration_minutes
            ? `${lesson.duration_minutes} minutes`
            : "Self-paced"}
        </span>
      </div>

      <div className="lesson-layout">
        <article className="panel lesson-content">
          <div className="eyebrow">LEARNING OBJECTIVES</div>
          <h2>By the end of this lesson, you should be able to:</h2>

          {lesson.learning_objectives.length > 0 ? (
            <ul className="objective-list">
              {lesson.learning_objectives.map((objective) => (
                <li key={objective}>
                  <CheckCircle2 size={17} />
                  {objective}
                </li>
              ))}
            </ul>
          ) : (
            <p className="muted-copy">
              No learning objectives have been published for this lesson yet.
            </p>
          )}

          <h2>Lesson content</h2>
          {lesson.content_markdown?.trim() ? (
            <div style={{ whiteSpace: "pre-wrap" }}>
              {lesson.content_markdown}
            </div>
          ) : (
            <p className="muted-copy">
              Lesson content has not been published yet.
            </p>
          )}

          {error && (
            <div className="empty-state" role="alert">
              {error}
            </div>
          )}

          {canComplete ? (
            <div className="lesson-actions">
              <button
                className={`primary-button ${completed ? "complete-button" : ""}`}
                onClick={onComplete}
                disabled={completed || loading}
              >
                {loading ? (
                  "Saving..."
                ) : completed ? (
                  <>
                    <Check size={16} /> Lesson completed
                  </>
                ) : (
                  <>
                    <CheckCircle2 size={16} /> Mark lesson complete
                  </>
                )}
              </button>
            </div>
          ) : (
            <p className="muted-copy">
              Preview mode: lesson progress is not recorded for administrator or trainer previews.
            </p>
          )}
        </article>

        <aside className="panel lesson-sidebar">
          <div className="eyebrow">IN THIS LESSON</div>
          {lesson.learning_objectives.map((objective, index) => (
            <div className="topic-item" key={`${index}-${objective}`}>
              <span>{index + 1}</span>
              {objective}
            </div>
          ))}
          <div className="sidebar-tip">
            <Sparkles size={16} />
            <p>
              Take notes as you learn and connect the lesson to your practical
              work.
            </p>
          </div>
        </aside>
      </div>
    </div>
  );
}

function AssessmentView({
  answers,
  setAnswers,
  submitted,
  setSubmitted,
  score,
}: {
  answers: Record<number, number>;
  setAnswers: (a: Record<number, number>) => void;
  submitted: boolean;
  setSubmitted: (b: boolean) => void;
  score: number;
}) {
  return (
    <>
      <div className="assessment-intro panel">
        <div className="assessment-icon">
          <ClipboardCheck size={22} />
        </div>
        <div>
          <span className="tag department">FORMATIVE PRACTICE</span>
          <h2>CRM Fundamentals knowledge check</h2>
          <p>
            Three sample questions to help you check your understanding. This is
            not a formal examination and does not issue a certificate.
          </p>
        </div>
        <span className="assessment-time">
          <Clock3 size={14} /> 5–8 min
        </span>
      </div>
      {questions.map((q, i) => (
        <div className="panel question-card" key={q.question}>
          <div className="question-top">
            <span>
              QUESTION {i + 1} OF {questions.length}
            </span>
            <span>
              {answers[i] !== undefined ? "Answered" : "Not answered"}
            </span>
          </div>
          <h3>{q.question}</h3>
          <div className="option-list">
            {q.options.map((option, j) => (
              <label
                className={`answer-option ${answers[i] === j ? "selected" : ""} ${submitted && j === q.answer ? "correct" : ""} ${submitted && answers[i] === j && j !== q.answer ? "incorrect" : ""}`}
                key={option}
              >
                <input
                  type="radio"
                  name={`q${i}`}
                  checked={answers[i] === j}
                  disabled={submitted}
                  onChange={() => setAnswers({ ...answers, [i]: j })}
                />
                <span>{option}</span>
                {submitted && j === q.answer && <CheckCircle2 size={16} />}
              </label>
            ))}
          </div>
          {submitted && (
            <div className="explanation">
              <strong>
                {answers[i] === q.answer ? "Correct" : "Review this concept"}
              </strong>
              <p>{q.explanation}</p>
            </div>
          )}
        </div>
      ))}
      <div className="assessment-submit">
        {submitted ? (
          <>
            <div className="score-result">
              <strong>
                {score}/{questions.length}
              </strong>
              <span>Sample practice score</span>
            </div>
            <button
              className="secondary-button"
              onClick={() => {
                setAnswers({});
                setSubmitted(false);
              }}
            >
              {" "}
              <RotateCw size={15} /> Try again
            </button>
          </>
        ) : (
          <button
            className="primary-button"
            disabled={Object.keys(answers).length !== questions.length}
            onClick={() => setSubmitted(true)}
          >
            Check my answers <ArrowRight size={15} />
          </button>
        )}
      </div>
    </>
  );
}

function FormalAssessmentPanel() {
  const repository = useMemo(
    () => new SupabaseLearnerAssessmentRepository(supabase),
    [],
  );
  const [available, setAvailable] = useState<
    Awaited<ReturnType<typeof repository.listAvailableAssessments>>
  >([]);
  const [attemptsByAssessment, setAttemptsByAssessment] = useState<
    Record<string, Awaited<ReturnType<typeof repository.listAttempts>>>
  >({});
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [assessment, setAssessment] = useState<
    Awaited<ReturnType<typeof repository.getLearnerAssessment>>
  >(null);
  const [attempt, setAttempt] = useState<
    Awaited<ReturnType<typeof repository.getAttempt>>
  >(null);
  const [responses, setResponses] = useState<
    Record<string, AssessmentResponseValue>
  >({});
  const [loading, setLoading] = useState(true);
  const [working, setWorking] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [aiMarkingState, setAiMarkingState] = useState<"IDLE" | "RUNNING" | "COMPLETED" | "NOT_REQUIRED" | "FAILED">("IDLE");
  const [aiMarkingMessage, setAiMarkingMessage] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    void repository
      .listAvailableAssessments()
      .then(async (items) => {
        if (cancelled) return;
        setAvailable(items);
        const histories = await Promise.all(
          items.map(async (item) => [
            item.id,
            await repository.listAttempts(item.id),
          ] as const),
        );
        if (!cancelled) {
          setAttemptsByAssessment(Object.fromEntries(histories));
        }
      })
      .catch((loadError: unknown) => {
        if (!cancelled) {
          setError(
            loadError instanceof Error
              ? loadError.message
              : "Could not load your formal assessments.",
          );
        }
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, [repository]);

  const openExistingAttempt = async (assessmentId: string, attemptId: string) => {
    setWorking(true);
    setError(null);
    try {
      const [existingAttempt, content] = await Promise.all([
        repository.getAttempt(attemptId),
        repository.getLearnerAssessment(assessmentId),
      ]);
      if (!existingAttempt || existingAttempt.assessmentKind !== "FORMAL_EXAM") {
        throw new Error("This assessment attempt is unavailable.");
      }
      if (!content || content.version.id !== existingAttempt.assessmentVersionId) {
        throw new Error("The original published assessment version is unavailable.");
      }
      const saved = await repository.getResponses(existingAttempt.id);
      setSelectedId(assessmentId);
      setAssessment(content);
      setAttempt(existingAttempt);
      setResponses(
        Object.fromEntries(saved.map((item) => [item.questionId, item.response])),
      );
      setAiMarkingState("IDLE");
      setAiMarkingMessage(null);
    } catch (openError) {
      setError(
        openError instanceof Error
          ? openError.message
          : "Could not reopen this assessment attempt.",
      );
    } finally {
      setWorking(false);
    }
  };

  const openAttempt = async (assessmentId: string) => {
    setWorking(true);
    setError(null);
    try {
      const nextAttempt = await repository.startAttempt(assessmentId);
      const content = await repository.getLearnerAssessment(assessmentId);
      if (!content || content.version.id !== nextAttempt.assessmentVersionId) {
        throw new Error("The published assessment version could not be confirmed.");
      }
      const saved = await repository.getResponses(nextAttempt.id);
      setSelectedId(assessmentId);
      setAssessment(content);
      setAttempt(nextAttempt);
      setResponses(
        Object.fromEntries(saved.map((item) => [item.questionId, item.response])),
      );
      setAttemptsByAssessment((current) => ({
        ...current,
        [assessmentId]: [
          ...(current[assessmentId] ?? []).filter((item) => item.id !== nextAttempt.id),
          nextAttempt,
        ].sort((a, b) => b.attemptNumber - a.attemptNumber),
      }));
    } catch (openError) {
      setError(
        openError instanceof Error
          ? openError.message
          : "Could not start this assessment.",
      );
    } finally {
      setWorking(false);
    }
  };

  const updateResponse = (
    questionId: string,
    value: AssessmentResponseValue,
  ) => {
    setResponses((current) => ({ ...current, [questionId]: value }));
  };

  const saveAllResponses = async () => {
    if (!attempt || !assessment) return;
    const unansweredRequired = assessment.questions.filter(
      (question) => question.required && !hasAssessmentResponse(responses[question.id]),
    );
    if (unansweredRequired.length > 0) {
      throw new Error(
        `Please answer all required questions. ${unansweredRequired.length} remain.`,
      );
    }
    for (const question of assessment.questions) {
      const response = responses[question.id];
      if (hasAssessmentResponse(response)) {
        await repository.saveResponse(attempt.id, question.id, response);
      }
    }
  };

  const saveProgress = async () => {
    setWorking(true);
    setError(null);
    try {
      await saveAllResponses();
      setError("Your answers have been saved.");
    } catch (saveError) {
      setError(
        saveError instanceof Error ? saveError.message : "Could not save your answers.",
      );
    } finally {
      setWorking(false);
    }
  };

  const runAiMarking = async (attemptId: string) => {
    setAiMarkingState("RUNNING");
    setAiMarkingMessage("Your submission is saved. The AI assessor is reviewing the written responses…");
    try {
      const result = await requestAiMarking(attemptId);
      if (result.status === "NOT_REQUIRED") {
        setAiMarkingState("NOT_REQUIRED");
        setAiMarkingMessage(result.message);
        return;
      }
      const refreshedAttempt = await repository.getAttempt(attemptId);
      if (refreshedAttempt) setAttempt(refreshedAttempt);
      setAiMarkingState("COMPLETED");
      setAiMarkingMessage("AI marking suggestions are ready. Your trainer must review and approve them before a result can be released.");
    } catch (markingError) {
      const refreshedAttempt = await repository.getAttempt(attemptId).catch(() => null);
      if (refreshedAttempt) setAttempt(refreshedAttempt);
      setAiMarkingState("FAILED");
      setAiMarkingMessage(
        markingError instanceof Error
          ? markingError.message
          : "AI marking could not be completed. Your submission is safe; you can retry.",
      );
    }
  };

  const submitAttempt = async () => {
    setWorking(true);
    setError(null);
    setAiMarkingState("IDLE");
    setAiMarkingMessage(null);
    try {
      await saveAllResponses();
      const updated = await repository.submitAttempt(attempt!.id);
      setAttempt(updated);
      await runAiMarking(updated.id);
    } catch (submitError) {
      setError(
        submitError instanceof Error
          ? submitError.message
          : "Could not submit this assessment.",
      );
    } finally {
      setWorking(false);
    }
  };

  const retryAiMarking = async () => {
    if (!attempt) return;
    setWorking(true);
    await runAiMarking(attempt.id);
    setWorking(false);
  };

  if (loading) {
    return (
      <section className="panel">
        <p>Loading your assigned formal assessments…</p>
      </section>
    );
  }

  return (
    <section className="formal-assessment-panel">
      <div className="panel assessment-intro">
        <div className="assessment-icon">
          <ClipboardCheck size={22} />
        </div>
        <div>
          <span className="tag mandatory">FORMAL ASSESSMENTS</span>
          <h2>Your assigned assessments</h2>
          <p>
            These examinations are retrieved from your active learning pathway.
            Your attempt, saved answers and submission are recorded securely.
          </p>
        </div>
      </div>

      {error && (
        <div className="panel" role="status">
          <p>{error}</p>
          {error === "Your answers have been saved." && (
            <span className="tag department">SAVED</span>
          )}
        </div>
      )}

      {!selectedId && (
        available.length === 0 ? (
          <div className="panel">
            <h3>No formal assessments are currently assigned</h3>
            <p>
              When a trainer publishes an assessment for one of your active
              pathways, it will appear here.
            </p>
          </div>
        ) : (
          available.map((item) => (
            <article className="panel question-card" key={item.id}>
              <div className="question-top">
                <span>{item.kind === "FORMAL_EXAM" ? "FORMAL EXAMINATION" : "PRACTICAL ASSESSMENT"}</span>
                <span>{item.durationMinutes ? `${item.durationMinutes} minutes` : "Timed by instructions"}</span>
              </div>
              <h3>{item.title}</h3>
              <p>{item.description || item.instructions || "Published assessment"}</p>
              {(attemptsByAssessment[item.id] ?? []).map((historyItem) => (
                <div className="explanation" key={historyItem.id}>
                  <strong>
                    Attempt {historyItem.attemptNumber} · {historyItem.status.replaceAll("_", " ")}
                  </strong>
                  <p>
                    {historyItem.status === "IN_PROGRESS"
                      ? "You have an unfinished attempt. Resume it to continue your saved answers."
                      : "Your submitted answers remain available for review."}
                  </p>
                  <button
                    className="secondary-button"
                    disabled={working}
                    onClick={() => void openExistingAttempt(item.id, historyItem.id)}
                  >
                    {historyItem.status === "IN_PROGRESS" ? "Resume attempt" : "View submitted attempt"}
                  </button>
                </div>
              ))}
              {(attemptsByAssessment[item.id] ?? []).length === 0 ? (
                <button
                  className="primary-button"
                  disabled={working || item.kind !== "FORMAL_EXAM"}
                  onClick={() => void openAttempt(item.id)}
                >
                  {item.kind === "FORMAL_EXAM" ? "Start examination" : "Practical workflow coming next"}
                  {item.kind === "FORMAL_EXAM" && <ArrowRight size={15} />}
                </button>
              ) : (
                <p className="muted">
                  A new attempt is unavailable until the existing result has been
                  released and the assessment's attempt policy permits another sitting.
                </p>
              )}
            </article>
          ))
        )
      )}

      {selectedId && assessment && attempt && (
        <>
          <div className="panel question-card">
            <div className="question-top">
              <span>ATTEMPT {attempt.attemptNumber}</span>
              <span>{attempt.status.replaceAll("_", " ")}</span>
            </div>
            <h2>{assessment.assessment.title}</h2>
            {assessment.version.instructions && <p>{assessment.version.instructions}</p>}
            <p>
              {assessment.questions.length} questions · Maximum score {assessment.version.maximumScore}
            </p>
          </div>

          {assessment.questions.map((question, index) => (
            <FormalAssessmentQuestion
              key={question.id}
              question={question}
              index={index}
              total={assessment.questions.length}
              value={responses[question.id]}
              disabled={attempt.status !== "IN_PROGRESS" || working}
              onChange={(value) => updateResponse(question.id, value)}
            />
          ))}

          {attempt.status === "IN_PROGRESS" ? (
            <div className="assessment-submit">
              <button className="secondary-button" disabled={working} onClick={() => void saveProgress()}>
                Save answers
              </button>
              <button className="primary-button" disabled={working} onClick={() => void submitAttempt()}>
                {working ? "Processing…" : "Submit examination"}
                <ArrowRight size={15} />
              </button>
            </div>
          ) : (
            <div className="panel">
              <strong>Submission recorded.</strong>
              <p>
                Your answers have been submitted securely. AI suggestions are not final grades; a trainer must approve them before your result is released.
              </p>
              {aiMarkingMessage && (
                <div className="explanation" role="status" aria-live="polite">
                  <strong>
                    {aiMarkingState === "RUNNING"
                      ? "AI marking in progress"
                      : aiMarkingState === "COMPLETED"
                        ? "Awaiting trainer approval"
                        : aiMarkingState === "NOT_REQUIRED"
                          ? "No AI marking needed"
                          : aiMarkingState === "FAILED"
                            ? "AI marking needs attention"
                            : "Submission saved"}
                  </strong>
                  <p>{aiMarkingMessage}</p>
                </div>
              )}
              {(attempt.status === "SUBMITTED" || attempt.status === "AWAITING_REVIEW") && (
                <button className="secondary-button" disabled={working} onClick={() => void retryAiMarking()}>
                  {working ? "Retrying…" : "Retry AI marking"}
                </button>
              )}
              <button
                className="secondary-button"
                onClick={() => {
                  setSelectedId(null);
                  setAssessment(null);
                  setAttempt(null);
                  setResponses({});
                  setError(null);
                  setAiMarkingState("IDLE");
                  setAiMarkingMessage(null);
                }}
              >
                Back to assessments
              </button>
            </div>
          )}
        </>
      )}
    </section>
  );
}

function hasAssessmentResponse(value: AssessmentResponseValue | undefined): boolean {
  if (typeof value === "string") return value.trim().length > 0;
  if (typeof value === "boolean") return true;
  return Array.isArray(value) && value.length > 0;
}

function FormalAssessmentQuestion({
  question,
  index,
  total,
  value,
  disabled,
  onChange,
}: {
  question: AssessmentQuestionDefinition;
  index: number;
  total: number;
  value: AssessmentResponseValue | undefined;
  disabled: boolean;
  onChange: (value: AssessmentResponseValue) => void;
}) {
  return (
    <article className="panel question-card">
      <div className="question-top">
        <span>QUESTION {index + 1} OF {total}</span>
        <span>{question.points} points{question.required ? " · Required" : " · Optional"}</span>
      </div>
      <h3>{question.prompt}</h3>
      {question.questionType === "SHORT_ANSWER" ? (
        <textarea
          className="form-input"
          rows={4}
          value={typeof value === "string" ? value : ""}
          disabled={disabled}
          onChange={(event) => onChange(event.target.value)}
          placeholder="Write your answer…"
        />
      ) : question.questionType === "MULTIPLE_CHOICE" ? (
        <div className="option-list">
          {question.options.map((option) => {
            const selected = Array.isArray(value) && value.includes(option.id);
            return (
              <label className={`answer-option ${selected ? "selected" : ""}`} key={option.id}>
                <input
                  type="checkbox"
                  checked={selected}
                  disabled={disabled}
                  onChange={(event) => {
                    const current = Array.isArray(value) ? value : [];
                    onChange(
                      event.target.checked
                        ? [...current, option.id]
                        : current.filter((id) => id !== option.id),
                    );
                  }}
                />
                <span>{option.text}</span>
              </label>
            );
          })}
        </div>
      ) : question.questionType === "TRUE_FALSE" ? (
        <div className="option-list">
          {[true, false].map((choice) => (
            <label className={`answer-option ${value === choice ? "selected" : ""}`} key={String(choice)}>
              <input
                type="radio"
                name={question.id}
                checked={value === choice}
                disabled={disabled}
                onChange={() => onChange(choice)}
              />
              <span>{choice ? "True" : "False"}</span>
            </label>
          ))}
        </div>
      ) : (
        <div className="option-list">
          {question.options.map((option) => (
            <label className={`answer-option ${value === option.id ? "selected" : ""}`} key={option.id}>
              <input
                type="radio"
                name={question.id}
                checked={value === option.id}
                disabled={disabled}
                onChange={() => onChange(option.id)}
              />
              <span>{option.text}</span>
            </label>
          ))}
        </div>
      )}
    </article>
  );
}

function FlashcardView({
  index,
  setIndex,
  flipped,
  setFlipped,
}: {
  index: number;
  setIndex: (n: number) => void;
  flipped: boolean;
  setFlipped: (b: boolean) => void;
}) {
  const card = flashcards[index];
  const move = (n: number) => {
    setIndex((n + flashcards.length) % flashcards.length);
    setFlipped(false);
  };
  return (
    <div className="flashcard-page">
      <div className="flashcard-header">
        <div>
          <h2>Quick knowledge review</h2>
          <p>Use these cards to reinforce the key ideas from the course.</p>
        </div>
        <span className="tag mandatory">
          {index + 1} OF {flashcards.length}
        </span>
      </div>
      <button
        className={`flashcard ${flipped ? "flipped" : ""}`}
        onClick={() => setFlipped(!flipped)}
      >
        <span className="flashcard-label">
          {flipped ? "ANSWER" : "QUESTION"}
        </span>
        <strong>{flipped ? card.back : card.front}</strong>
        <span className="flip-hint">
          <RotateCw size={14} /> Tap to{" "}
          {flipped ? "see question" : "reveal answer"}
        </span>
      </button>
      <div className="flashcard-controls">
        <button className="secondary-button" onClick={() => move(index - 1)}>
          <ChevronLeft size={16} /> Previous
        </button>
        <div className="dots">
          {flashcards.map((_, i) => (
            <button
              key={i}
              aria-label={`Go to card ${i + 1}`}
              className={i === index ? "active" : ""}
              onClick={() => move(i)}
            />
          ))}
        </div>
        <button className="secondary-button" onClick={() => move(index + 1)}>
          Next <ChevronRight size={16} />
        </button>
      </div>
      <p className="muted-copy centered-copy">
        These are sample prototype flashcards. The complete approved 40-card set
        will be loaded during course integration.
      </p>
    </div>
  );
}

function AssignmentsView({
  open,
  setOpen,
  text,
  setText,
  submitted,
  onSubmit,
}: {
  open: number | null;
  setOpen: (n: number | null) => void;
  text: string;
  setText: (s: string) => void;
  submitted: number[];
  onSubmit: () => void;
}) {
  return (
    <>
      <div className="assignment-intro panel">
        <div className="assessment-icon">
          <BriefcaseBusiness size={22} />
        </div>
        <div>
          <h2>Practical assignments</h2>
          <p>
            Apply what you learn through five practical tasks. Your work will
            ultimately be reviewed by an authorised trainer.
          </p>
        </div>
        <span className="tag mandatory">5 TASKS</span>
      </div>
      <div className="assignment-list">
        {assignments.map((a, i) => (
          <div className="panel assignment-card" key={a.title}>
            <div className="assignment-number">
              {String(i + 1).padStart(2, "0")}
            </div>
            <div className="assignment-body">
              <div className="assignment-meta">
                <span>{a.due}</span>
                <span
                  className={
                    submitted.includes(i)
                      ? "status-submitted"
                      : "status-pending"
                  }
                >
                  {submitted.includes(i) ? "Submitted in demo" : a.status}
                </span>
              </div>
              <h3>{a.title}</h3>
              <p>{a.detail}</p>
              {open === i && (
                <div className="submission-box">
                  <label htmlFor="assignment-response">
                    Your response / submission note
                  </label>
                  <textarea
                    id="assignment-response"
                    rows={4}
                    value={text}
                    onChange={(e) => setText(e.target.value)}
                    placeholder="Describe your approach or add a link to your work (demo only)."
                  />
                  <p>
                    This local prototype does not upload files or send work to a
                    trainer.
                  </p>
                  <div className="submission-actions">
                    <button
                      className="secondary-button"
                      onClick={() => {
                        setOpen(null);
                        setText("");
                      }}
                    >
                      Cancel
                    </button>
                    <button
                      className="primary-button"
                      disabled={!text.trim()}
                      onClick={onSubmit}
                    >
                      Save demo submission
                    </button>
                  </div>
                </div>
              )}
            </div>
            <button
              className="secondary-button assignment-action"
              disabled={submitted.includes(i)}
              onClick={() => {
                setOpen(open === i ? null : i);
                setText("");
              }}
            >
              {submitted.includes(i)
                ? "Saved"
                : open === i
                  ? "Close"
                  : "Open task"}{" "}
              <ChevronRight size={15} />
            </button>
          </div>
        ))}
      </div>
    </>
  );
}


function FeedbackView({
  quizSubmitted,
  score,
  questionCount,
  submittedAssignments,
}: {
  quizSubmitted: boolean;
  score: number;
  questionCount: number;
  submittedAssignments: number[];
}) {
  return (
    <div className="feedback-page">
      <div className="panel assessment-intro">
        <div className="assessment-icon">
          <ClipboardCheck size={22} />
        </div>
        <div>
          <span className="tag department">LEARNING REVIEW</span>
          <h2>Your feedback and results</h2>
          <p>
            Review your assessment results, practical submissions,
            trainer feedback and recognised competencies.
          </p>
        </div>
      </div>

      <section className="panel">
        <div className="assessment-icon">
          <ClipboardCheck size={20} />
        </div>
        <h3>Knowledge check</h3>
        {quizSubmitted ? (
          <>
            <strong>
              {score}/{questionCount}
            </strong>
            <p>Formative practice score</p>
            <span className="tag department">
              PRACTICE COMPLETED
            </span>
          </>
        ) : (
          <>
            <strong>Not attempted</strong>
            <p>Your formative practice result will appear here.</p>
          </>
        )}
        <p>
          This result contributes to your overall competency
          assessment alongside practical evidence.
        </p>
      </section>

      <section className="panel">
        <div className="section-toolbar">
          <div>
            <h2>Practical assignment submissions</h2>
            <p>
              {submittedAssignments.length} of {assignments.length} demo
              submissions saved.
            </p>
          </div>
          <span className="tag mandatory">DEMO RECORDS</span>
        </div>

        {submittedAssignments.length > 0 ? (
          <div className="assignment-list">
            {submittedAssignments.map((index) => (
              <div className="assignment-card" key={index}>
                <div className="assignment-body">
                  <h3>
                    {assignments[index]?.title ?? `Assignment ${index + 1}`}
                  </h3>
                  <span className="status-submitted">
                    Saved in local demo
                  </span>
                </div>
              </div>
            ))}
          </div>
        ) : (
          <p>No practical assignment submissions have been saved yet.</p>
        )}

        <p>
          These are local prototype records. They have not been uploaded
          or sent to a trainer.
        </p>
      </section>

      <section className="panel">
        <div className="section-toolbar">
          <div>
            <h2>Trainer feedback</h2>
            <p>Feedback from an authorised GeekHub trainer.</p>
          </div>
          <span className="tag department">PENDING</span>
        </div>

        <div className="feedback-empty">
          <Clock3 size={22} />
          <h3>No trainer review yet</h3>
          <p>
            Trainer comments, improvement actions and assessment
            decisions will appear here once a real submission has
            been reviewed.
          </p>
        </div>
      </section>

      <section className="panel">
        <div className="assessment-icon">
          <Award size={20} />
        </div>
        <h3>Competency recognition</h3>
        <p>
          Completing lessons or attempting a practice quiz does not
          automatically earn a competency badge.
        </p>
        <p>
          Your Sales Support competency will be recognised after
          the required practical evidence has been assessed and verified
          by an authorised GeekHub reviewer.
        </p>
        <span className="tag department">VERIFICATION REQUIRED</span>
      </section>
    </div>
  );
}

function BadgesView({ progress }: { progress: number }) {
  return (
    <div className="badge-grid">
      <div className="panel badge-card locked">
        <div className="badge-art">
          <Award size={30} />
        </div>
        <span className="tag department">IN PROGRESS</span>
        <h3>CRM Foundations</h3>
        <p>
          Recognises completion of the core learning path and the required
          knowledge and practical checks.
        </p>
        <div className="progress-track">
          <div className="progress-fill" style={{ width: `${progress}%` }} />
        </div>
        <span className="badge-condition">
          {progress}% of lessons completed · verification still required
        </span>
      </div>
      <div className="panel badge-card locked">
        <div className="badge-art purple-art">
          <Star size={30} />
        </div>
        <span className="tag department">NOT YET AVAILABLE</span>
        <h3>Sales Support Ready</h3>
        <p>
          Recognises demonstrated sales-support capability through an authorised
          practical assessment.
        </p>
        <span className="badge-condition">Requires trainer verification</span>
      </div>
      <div className="panel badge-note">
        <ShieldCheck size={22} />
        <h3>Credentials are earned, not self-awarded</h3>
        <p>
          Completing a lesson or practice quiz alone does not confer a badge or
          certificate. An authorised reviewer must verify the required evidence.
        </p>
      </div>
    </div>
  );
}

function LearningAdministrationView({
  data,
  loading,
  error,
  onRetry,
  onBack,
}: {
  data: LearningAdministrationOverview | null;
  loading: boolean;
  error: string | null;
  onRetry: () => void;
  onBack: () => void;
}) {
  const profileName = (id: string) =>
    data?.profiles.find((profile) => profile.id === id)?.display_name ??
    "Learner";

  const activeEnrolments =
    data?.enrolments.filter((item) => item.status === "ACTIVE").length ?? 0;
  const completedLessons =
    data?.progress.filter((item) => item.status === "COMPLETED").length ?? 0;
  const pendingReviews =
    data?.achievements.filter((item) => item.review_status === "PENDING").length ?? 0;

  return (
    <section className="dashboard-grid">
      <div className="panel learning-panel">
        <div className="eyebrow">GEEKHUB SKILLS LAB · ADMINISTRATION</div>
        <h2>Learning administration</h2>
        <p>
          Review learning pathways, department ownership, learning content,
          learner activity and competency evidence. This workspace is
          read-only.
        </p>
        <button type="button" className="text-button" onClick={onBack}>
          <ChevronLeft size={15} /> Back to Admin Dashboard
        </button>
      </div>

      {loading && (
        <div className="panel learning-panel">
          <p>Loading authorised learning administration data…</p>
        </div>
      )}

      {!loading && error && (
        <div className="panel learning-panel">
          <h2>Could not load learning administration</h2>
          <p>{error}</p>
          <button type="button" className="primary-button" onClick={onRetry}>
            <RotateCw size={15} /> Try again
          </button>
        </div>
      )}

      {!loading && !error && data && (
        <>
          <div className="panel next-panel">
            <div className="eyebrow">LEARNING OVERVIEW</div>
            <h2>Skills Lab at a glance</h2>
            <div className="stats-grid">
              <StatCard
                icon={<BookOpen />}
                label="Pathways"
                value={String(data.pathways.length)}
                detail="All pathways visible to you"
              />
              <StatCard
                icon={<GraduationCap />}
                label="Modules"
                value={String(data.modules.length)}
                detail="Across visible pathways"
              />
              <StatCard
                icon={<ClipboardCheck />}
                label="Lessons"
                value={String(data.lessons.length)}
                detail="Learning content items"
              />
              <StatCard
                icon={<Users />}
                label="Active enrolments"
                value={String(activeEnrolments)}
                detail="Currently active learners"
              />
              <StatCard
                icon={<CheckCircle2 />}
                label="Lessons completed"
                value={String(completedLessons)}
                detail="Recorded learner completions"
              />
              <StatCard
                icon={<Target />}
                label="Pending evidence"
                value={String(pendingReviews)}
                detail="Awaiting competency review"
              />
            </div>
          </div>

          <div className="panel learning-panel">
            <div className="eyebrow">PATHWAY DIRECTORY</div>
            <h2>Learning pathways</h2>
            <p>
              Pathways and related records are limited to what your account is
              authorised to view.
            </p>

            {data.pathways.length === 0 ? (
              <div className="panel next-panel">
                <h3>No pathways are available yet</h3>
                <p>
                  Once pathways are created and made visible to your account,
                  their ownership, modules, lessons, enrolments and competency
                  activity will appear here.
                </p>
              </div>
            ) : (
              <div className="dashboard-grid">
                {data.pathways.map((pathway) => {
                  const pathwayModules = data.modules.filter(
                    (module) => module.pathway_id === pathway.id,
                  );
                  const moduleIds = pathwayModules.map((module) => module.id);
                  const pathwayLessons = data.lessons.filter((lesson) =>
                    moduleIds.includes(lesson.module_id),
                  );
                  const lessonIds = pathwayLessons.map((lesson) => lesson.id);
                  const pathwayEnrolments = data.enrolments.filter(
                    (item) => item.pathway_id === pathway.id,
                  );
                  const pathwayProgress = data.progress.filter((item) =>
                    lessonIds.includes(item.lesson_id),
                  );
                  const mappings = data.moduleCompetencies.filter((item) =>
                    moduleIds.includes(item.module_id),
                  );
                  const competencyIds = [
                    ...new Set(mappings.map((item) => item.competency_id)),
                  ];
                  const pathwayCompetencies = data.competencies.filter(
                    (item) => competencyIds.includes(item.id),
                  );
                  const pathwayAchievements = data.achievements.filter(
                    (item) =>
                      competencyIds.includes(item.competency_id) &&
                      (!item.module_id || moduleIds.includes(item.module_id)),
                  );
                  const owners = data.pathwayDepartments
                    .filter((item) => item.pathway_id === pathway.id)
                    .map((item) =>
                      data.departments.find(
                        (department) => department.id === item.department_id,
                      ),
                    )
                    .filter(
                      (department): department is NonNullable<typeof department> =>
                        Boolean(department),
                    );

                  return (
                    <div className="panel next-panel" key={pathway.id}>
                      <div className="eyebrow">
                        {pathway.pathway_type} · {pathway.status}
                      </div>
                      <h3>{pathway.title}</h3>
                      <p>{pathway.description || "No pathway description provided."}</p>
                      <p>
                        <strong>Ownership:</strong>{" "}
                        {pathway.pathway_type === "SHARED"
                          ? "Shared across GeekHub"
                          : owners.length
                            ? owners.map((owner) => owner.name).join(", ")
                            : "No visible department association"}
                      </p>
                      <div className="stats-grid">
                        <StatCard
                          icon={<BookOpen />}
                          label="Modules"
                          value={String(pathwayModules.length)}
                          detail="In this pathway"
                        />
                        <StatCard
                          icon={<ClipboardCheck />}
                          label="Lessons"
                          value={String(pathwayLessons.length)}
                          detail="In this pathway"
                        />
                        <StatCard
                          icon={<Users />}
                          label="Enrolments"
                          value={String(pathwayEnrolments.length)}
                          detail={String(
                            pathwayEnrolments.filter(
                              (item) => item.status === "ACTIVE",
                            ).length,
                          ) + " active"}
                        />
                        <StatCard
                          icon={<CheckCircle2 />}
                          label="Lesson completions"
                          value={String(
                            pathwayProgress.filter(
                              (item) => item.status === "COMPLETED",
                            ).length,
                          )}
                          detail="Recorded in this pathway"
                        />
                      </div>

                      <h4>Modules and lessons</h4>
                      {pathwayModules.length === 0 ? (
                        <p>No modules have been added.</p>
                      ) : (
                        pathwayModules.map((module) => {
                          const moduleLessons = pathwayLessons.filter(
                            (lesson) => lesson.module_id === module.id,
                          );
                          const moduleCompetencyNames = mappings
                            .filter((item) => item.module_id === module.id)
                            .map(
                              (item) =>
                                pathwayCompetencies.find(
                                  (competency) =>
                                    competency.id === item.competency_id,
                                )?.name,
                            )
                            .filter((name): name is string => Boolean(name));

                          return (
                            <div key={module.id}>
                              <strong>{module.position}. {module.title}</strong>
                              {module.summary && <p>{module.summary}</p>}
                              {moduleLessons.length ? (
                                <ul>
                                  {moduleLessons.map((lesson) => (
                                    <li key={lesson.id}>
                                      {lesson.title}
                                      {lesson.is_required ? " · Required" : ""}
                                    </li>
                                  ))}
                                </ul>
                              ) : (
                                <p>No lessons in this module.</p>
                              )}
                              <p>
                                <strong>Competencies:</strong>{" "}
                                {moduleCompetencyNames.length
                                  ? moduleCompetencyNames.join(", ")
                                  : "None mapped"}
                              </p>
                            </div>
                          );
                        })
                      )}

                      <h4>Competency evidence</h4>
                      {pathwayAchievements.length === 0 ? (
                        <p>No competency evidence is recorded for this pathway.</p>
                      ) : (
                        <ul>
                          {pathwayAchievements.map((achievement) => {
                            const competency = pathwayCompetencies.find(
                              (item) => item.id === achievement.competency_id,
                            );
                            return (
                              <li key={achievement.id}>
                                <strong>
                                  {profileName(achievement.learner_id)}
                                </strong>
                                {" — "}
                                {competency?.name ?? "Competency"}
                                {" · "}
                                {achievement.review_status.replaceAll("_", " ")}
                                {achievement.evidence_description
                                  ? ": " + achievement.evidence_description
                                  : ""}
                                {achievement.reviewer_notes
                                  ? " · Reviewer note: " + achievement.reviewer_notes
                                  : ""}
                              </li>
                            );
                          })}
                        </ul>
                      )}

                      <h4>Learner activity</h4>
                      {pathwayEnrolments.length === 0 ? (
                        <p>No learners are enrolled in this pathway.</p>
                      ) : (
                        <ul>
                          {pathwayEnrolments.map((enrolment) => {
                            const learnerLessonIds = new Set(
                              pathwayProgress
                                .filter(
                                  (item) => item.learner_id === enrolment.learner_id,
                                )
                                .map((item) => item.lesson_id),
                            );
                            const learnerCompleted = pathwayProgress.filter(
                              (item) =>
                                item.learner_id === enrolment.learner_id &&
                                item.status === "COMPLETED",
                            ).length;
                            return (
                              <li key={enrolment.id}>
                                <strong>{profileName(enrolment.learner_id)}</strong>
                                {" · "}
                                {enrolment.status}
                                {" · "}
                                {learnerCompleted} lesson completions
                                {" · "}
                                {learnerLessonIds.size} lessons accessed
                              </li>
                            );
                          })}
                        </ul>
                      )}
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        </>
      )}
    </section>
  );
}

function StatCard({
  icon,
  label,
  value,
  detail,
}: {
  icon: ReactNode;
  label: string;
  value: string;
  detail: string;
}) {
  return (
    <div className="stat-card">
      <div className="stat-top">
        <span className="stat-icon">{icon}</span>
        <span className="stat-label">{label}</span>
      </div>
      <strong className="stat-value">{value}</strong>
      <span className="stat-detail">{detail}</span>
    </div>
  );
}

export default App;
