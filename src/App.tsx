import { useState, type ReactNode } from "react";
import {
  Award,
  BookOpen,
  BriefcaseBusiness,
  CalendarDays,
  CheckCircle2,
  ChevronRight,
  ClipboardCheck,
  GraduationCap,
  LayoutDashboard,
  LifeBuoy,
  LockKeyhole,
  Menu,
  Search,
  Settings2,
  ShieldCheck,
  Sparkles,
  Users,
} from "lucide-react";

type View = "Overview" | "My learning" | "Assessments" | "Badges" | "My assignments";

const navigation: { label: View; icon: typeof LayoutDashboard }[] = [
  { label: "Overview", icon: LayoutDashboard },
  { label: "My learning", icon: BookOpen },
  { label: "Assessments", icon: ClipboardCheck },
  { label: "Badges", icon: Award },
  { label: "My assignments", icon: BriefcaseBusiness },
];

function App() {
  const [activeView, setActiveView] = useState<View>("Overview");
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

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

        <div className="workspace-label">LEARNING WORKSPACE</div>
        <nav className="main-nav" aria-label="Main navigation">
          {navigation.map(({ label, icon: Icon }) => (
            <button
              className={`nav-link ${activeView === label ? "active" : ""}`}
              key={label}
              onClick={() => {
                setActiveView(label);
                setMobileMenuOpen(false);
              }}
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
            <p>Contact your training manager for support with your learning path.</p>
          </div>
          <button className="nav-link muted-link">
            <Settings2 size={18} />
            <span>Settings</span>
          </button>
          <div className="profile-mini">
            <div className="avatar">GH</div>
            <div className="profile-mini-text">
              <strong>Team member</strong>
              <span>Member workspace</span>
            </div>
            <ChevronRight size={16} />
          </div>
        </div>
      </aside>

      <main className="main-panel">
        <header className="topbar">
          <button
            className="mobile-menu-button"
            aria-label="Toggle navigation"
            onClick={() => setMobileMenuOpen((open) => !open)}
          >
            <Menu size={20} />
          </button>
          <div className="breadcrumb">Skills Lab <span>/</span> {activeView}</div>
          <div className="topbar-actions">
            <span className="private-label"><LockKeyhole size={13} /> Private team academy</span>
            <button className="icon-button" aria-label="Search"><Search size={18} /></button>
            <div className="avatar avatar-small">GH</div>
          </div>
        </header>

        <div className="content">
          <div className="welcome-row">
            <div>
              <div className="eyebrow"><Sparkles size={14} /> YOUR PROFESSIONAL DEVELOPMENT</div>
              <h1>{activeView === "Overview" ? "Welcome to Skills Lab" : activeView}</h1>
              <p className="subheading">
                {activeView === "Overview"
                  ? "Your learning, assessments and professional growth — all in one place."
                  : `Your personal ${activeView.toLowerCase()} workspace.`}
              </p>
            </div>
            <div className="date-chip"><CalendarDays size={15} /> Member workspace preview</div>
          </div>

          {activeView === "Overview" ? (
            <>
              <section className="stats-grid" aria-label="Learning summary">
                <StatCard icon={<BookOpen />} label="Learning paths" value="2" detail="1 core · 1 departmental" />
                <StatCard icon={<CheckCircle2 />} label="Lessons completed" value="0 / 5" detail="Start with the core course" />
                <StatCard icon={<ClipboardCheck />} label="Assessments" value="0" detail="No formal attempts yet" />
                <StatCard icon={<Award />} label="Badges earned" value="0" detail="Earned through verified skills" />
              </section>

              <section className="dashboard-grid">
                <div className="panel learning-panel">
                  <div className="panel-heading">
                    <div>
                      <div className="eyebrow">YOUR LEARNING PATHS</div>
                      <h2>Continue your development</h2>
                    </div>
                    <button className="text-button" onClick={() => setActiveView("My learning")}>View all <ChevronRight size={15} /></button>
                  </div>
                  <div className="course-card">
                    <div className="course-icon teal-icon"><BriefcaseBusiness size={21} /></div>
                    <div className="course-content">
                      <div className="course-meta"><span className="tag mandatory">MANDATORY CORE</span><span>5 lessons</span></div>
                      <h3>Sales Support &amp; CRM Fundamentals</h3>
                      <p>Build the sales support knowledge expected of every GeekHub team member.</p>
                      <div className="progress-track"><div className="progress-fill" style={{ width: "0%" }} /></div>
                      <div className="progress-caption"><span>Not started</span><span>0% complete</span></div>
                    </div>
                    <ChevronRight className="course-arrow" size={19} />
                  </div>
                  <div className="course-card">
                    <div className="course-icon purple-icon"><GraduationCap size={21} /></div>
                    <div className="course-content">
                      <div className="course-meta"><span className="tag department">DEPARTMENTAL</span><span>Coming soon</span></div>
                      <h3>Department learning path</h3>
                      <p>Your role-specific curriculum will appear here once assigned.</p>
                      <div className="progress-track"><div className="progress-fill purple-fill" style={{ width: "0%" }} /></div>
                      <div className="progress-caption"><span>Not assigned</span><span>—</span></div>
                    </div>
                    <ChevronRight className="course-arrow" size={19} />
                  </div>
                </div>

                <div className="right-column">
                  <div className="panel next-panel">
                    <div className="eyebrow">UP NEXT</div>
                    <h2>Your next steps</h2>
                    <div className="next-step">
                      <div className="step-icon"><BookOpen size={17} /></div>
                      <div><strong>Begin the core course</strong><span>Sales Support &amp; CRM Fundamentals</span></div>
                    </div>
                    <div className="next-step">
                      <div className="step-icon"><ClipboardCheck size={17} /></div>
                      <div><strong>Complete practice activities</strong><span>Prepare before the formal exam</span></div>
                    </div>
                    <div className="next-step">
                      <div className="step-icon"><ShieldCheck size={17} /></div>
                      <div><strong>Demonstrate your skills</strong><span>Knowledge exam and practical review</span></div>
                    </div>
                  </div>

                  <div className="panel recognition-panel">
                    <div className="recognition-icon"><Award size={22} /></div>
                    <div>
                      <h3>Your achievements live here</h3>
                      <p>Badges are awarded when you demonstrate and verify the required competencies.</p>
                      <button className="text-button" onClick={() => setActiveView("Badges")}>Explore badges <ChevronRight size={15} /></button>
                    </div>
                  </div>
                </div>
              </section>

              <section className="bottom-banner">
                <div className="banner-icon"><Users size={20} /></div>
                <div>
                  <strong>Learn together. Demonstrate capability. Grow professionally.</strong>
                  <p>GeekHub Skills Lab connects learning with the work we deliver every day.</p>
                </div>
                <span className="banner-motto">RESEARCH. REACH. RESULTS.</span>
              </section>
            </>
          ) : (
            <section className="panel placeholder-panel">
              <div className="placeholder-icon"><Settings2 size={24} /></div>
              <h2>{activeView} is being prepared</h2>
              <p>This area will be connected to your personal learning records when authentication and the database are configured.</p>
              <span className="tag department">FOUNDATION BUILD</span>
            </section>
          )}

          <footer className="footer-note">
            <span>GeekHub Skills Lab</span>
            <span>Private team learning platform · Foundation preview</span>
          </footer>
        </div>
      </main>
    </div>
  );
}

function StatCard({ icon, label, value, detail }: { icon: ReactNode; label: string; value: string; detail: string }) {
  return (
    <div className="stat-card">
      <div className="stat-top"><span className="stat-icon">{icon}</span><span className="stat-label">{label}</span></div>
      <strong className="stat-value">{value}</strong>
      <span className="stat-detail">{detail}</span>
    </div>
  );
}

export default App;
