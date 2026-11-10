import { useMemo, useState, type ReactNode } from "react";
import {
  Award, BookOpen, BriefcaseBusiness, Check, CheckCircle2, ChevronLeft,
  ChevronRight, CircleHelp, ClipboardCheck, Clock3, FileText, GraduationCap,
  LayoutDashboard, LifeBuoy, LockKeyhole, Menu, Play, Search, ShieldCheck,
  Sparkles, Star, Target, X, RotateCw, ArrowRight, BookMarked,
} from "lucide-react";

type View = "Overview" | "My learning" | "Assessments" | "Flashcards" | "My assignments" | "Badges";
type Lesson = { id: number; title: string; duration: string; summary: string; topics: string[] };

const lessons: Lesson[] = [
  { id: 1, title: "CRM Fundamentals", duration: "20 min", summary: "Understand what a CRM is, why organisations use it, and how good customer records support consistent work.", topics: ["What a CRM is and what it is not", "The customer lifecycle", "The GeekHub prospect workflow", "Evidence-based record keeping"] },
  { id: 2, title: "Understanding HubSpot", duration: "25 min", summary: "Learn the core HubSpot objects and distinguish lifecycle stage, lead status and Deal stage.", topics: ["Companies, contacts and deals", "Lifecycle stage vs lead status vs Deal stage", "Activities, notes and ownership", "Operational contact vs decision-maker"] },
  { id: 3, title: "Managing a Sales Pipeline", duration: "25 min", summary: "Track opportunities through clearly defined stages and progress them only when evidence supports the change.", topics: ["Pipeline stages and exit criteria", "Next actions and follow-up dates", "Deal ownership and handovers", "Forecasting without guesswork"] },
  { id: 4, title: "CRM Data Management", duration: "20 min", summary: "Keep records accurate, useful, consistent and respectful of privacy.", topics: ["Data quality and deduplication", "Research sources and confidence", "Data minimisation and access", "Updating records responsibly"] },
  { id: 5, title: "Reporting and Accountability", duration: "20 min", summary: "Use clear metric definitions and reliable evidence to report progress and outcomes.", topics: ["Activity vs outcome metrics", "Conversion rates and valid cohorts", "Reporting cadence and accountability", "Explaining limitations in data"] },
];

const flashcards = [
  { front: "What is a CRM?", back: "A system and set of practices for organising customer and prospect information, interactions, ownership and follow-up." },
  { front: "Is every prospect automatically a Deal?", back: "No. A prospect is a researched potential opportunity. Create a Deal when it meets the organisation’s defined opportunity criteria." },
  { front: "What is the difference between lifecycle stage and Deal stage?", back: "Lifecycle stage describes a contact or company’s relationship with the business. Deal stage describes the progress of a specific sales opportunity." },
  { front: "What makes a research note useful?", back: "A source, date, concise finding, confidence level and a clear distinction between verified facts and assumptions." },
  { front: "Why can aggregate totals produce a misleading conversion rate?", back: "The numerator and denominator may represent different people or time periods. A valid rate needs a defined, matching cohort." },
];

const assignments = [
  { title: "Build a prospect record", detail: "Research a Kenyan organisation and create a structured, evidence-based prospect profile.", status: "Not started", due: "Practical task" },
  { title: "Map the HubSpot record", detail: "Identify the correct company, contact, lifecycle and opportunity information in a sample scenario.", status: "Not started", due: "Practical task" },
  { title: "Manage an opportunity", detail: "Recommend evidence-based Deal stage movement, ownership and next actions.", status: "Not started", due: "Practical task" },
  { title: "Audit CRM data quality", detail: "Review sample records for accuracy, duplication, completeness and privacy risks.", status: "Not started", due: "Practical task" },
  { title: "Prepare a performance report", detail: "Define metrics and produce a concise report that explains what the data can and cannot prove.", status: "Not started", due: "Practical task" },
];

const questions = [
  { question: "Which statement best describes a CRM?", options: ["A tool used only to send marketing emails", "A system for organising customer information and interactions", "A replacement for every business process", "A list of email addresses"], answer: 1, explanation: "A CRM combines organised records and practices for managing relationships and follow-up." },
  { question: "A prospect has asked for a proposal outline, but budget and scope are not confirmed. What should you do?", options: ["Mark the engagement as won", "Assume the budget and create a forecast", "Record the request and research what remains unknown", "Delete the prospect"], answer: 2, explanation: "Record the evidence and unknowns. A request for an outline is not approval to proceed." },
  { question: "What is required for a meaningful conversion rate?", options: ["Any two totals", "A matching, clearly defined cohort and period", "A large number of website visits", "A percentage without a denominator"], answer: 1, explanation: "The numerator and denominator must refer to the same defined population and measurement window." },
];

function App() {
  const [activeView, setActiveView] = useState<View>("Overview");
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [selectedLesson, setSelectedLesson] = useState<number | null>(null);
  const [completed, setCompleted] = useState<number[]>([]);
  const [cardIndex, setCardIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const [quizAnswers, setQuizAnswers] = useState<Record<number, number>>({});
  const [quizSubmitted, setQuizSubmitted] = useState(false);
  const [searchTerm, setSearchTerm] = useState("");
  const [assignmentOpen, setAssignmentOpen] = useState<number | null>(null);
  const [submissionText, setSubmissionText] = useState("");
  const [submittedAssignments, setSubmittedAssignments] = useState<number[]>([]);

  const progress = Math.round((completed.length / lessons.length) * 100);
  const score = useMemo(() => questions.reduce((total, q, i) => total + (quizAnswers[i] === q.answer ? 1 : 0), 0), [quizAnswers]);
  const nav: { label: View; icon: typeof LayoutDashboard }[] = [
    { label: "Overview", icon: LayoutDashboard }, { label: "My learning", icon: BookOpen },
    { label: "Assessments", icon: ClipboardCheck }, { label: "Flashcards", icon: BookMarked },
    { label: "My assignments", icon: BriefcaseBusiness }, { label: "Badges", icon: Award },
  ];

  const openLesson = (id: number) => { setSelectedLesson(id); setActiveView("My learning"); };
  const toggleComplete = (id: number) => setCompleted((prev) => prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]);
  const changeView = (view: View) => { setActiveView(view); setSelectedLesson(null); setMobileMenuOpen(false); };

  return (
    <div className="app-shell">
      <aside className={`sidebar ${mobileMenuOpen ? "sidebar-open" : ""}`}>
        <div className="brand"><div className="brand-mark">G</div><div><strong>GeekHub</strong><span>SKILLS LAB</span></div></div>
        <div className="workspace-label">LEARNING WORKSPACE</div>
        <nav className="main-nav" aria-label="Main navigation">
          {nav.map(({ label, icon: Icon }) => <button key={label} className={`nav-link ${activeView === label ? "active" : ""}`} onClick={() => changeView(label)}><Icon size={18}/><span>{label}</span>{label === "Assessments" && <span className="nav-count">1</span>}</button>)}
        </nav>
        <div className="sidebar-bottom">
          <div className="help-card"><LifeBuoy size={18}/><strong>Need help?</strong><p>Contact your training manager for support with your learning path.</p></div>
          <div className="profile-mini"><div className="avatar">GH</div><div className="profile-mini-text"><strong>Demo learner</strong><span>Member workspace</span></div><LockKeyhole size={15}/></div>
        </div>
      </aside>

      <main className="main-panel">
        <header className="topbar">
          <button className="mobile-menu-button" aria-label="Toggle navigation" onClick={() => setMobileMenuOpen((v) => !v)}><Menu size={20}/></button>
          <div className="breadcrumb">Skills Lab <span>/</span> {selectedLesson ? "Lesson" : activeView}</div>
          <div className="topbar-actions"><span className="private-label"><LockKeyhole size={13}/> Private team academy</span><div className="avatar avatar-small">GH</div></div>
        </header>

        <div className="content">
          {selectedLesson ? (
            <LessonView lesson={lessons[selectedLesson - 1]} completed={completed.includes(selectedLesson)} onBack={() => setSelectedLesson(null)} onToggle={() => toggleComplete(selectedLesson)} onNext={() => selectedLesson < lessons.length ? setSelectedLesson(selectedLesson + 1) : setSelectedLesson(null)}/>
          ) : (
            <>
              <div className="welcome-row"><div><div className="eyebrow"><Sparkles size={14}/> YOUR PROFESSIONAL DEVELOPMENT</div><h1>{activeView === "Overview" ? "Welcome to Skills Lab" : activeView}</h1><p className="subheading">{activeView === "Overview" ? "Your learning, assessments and professional growth — all in one place." : `Your personal ${activeView.toLowerCase()} workspace.`}</p></div><div className="date-chip"><LockKeyhole size={14}/> Prototype · Demo data</div></div>
              {activeView === "Overview" && <Overview progress={progress} completed={completed.length} onOpenCourse={() => changeView("My learning")} onOpenAssignments={() => changeView("My assignments")}/>}
              {activeView === "My learning" && <LearningView progress={progress} completed={completed} searchTerm={searchTerm} setSearchTerm={setSearchTerm} onOpenLesson={openLesson}/>}
              {activeView === "Assessments" && <AssessmentView answers={quizAnswers} setAnswers={setQuizAnswers} submitted={quizSubmitted} setSubmitted={setQuizSubmitted} score={score}/>}
              {activeView === "Flashcards" && <FlashcardView index={cardIndex} setIndex={setCardIndex} flipped={flipped} setFlipped={setFlipped}/>}
              {activeView === "My assignments" && <AssignmentsView open={assignmentOpen} setOpen={setAssignmentOpen} text={submissionText} setText={setSubmissionText} submitted={submittedAssignments} onSubmit={() => { if (assignmentOpen !== null && submissionText.trim()) { setSubmittedAssignments((prev) => [...new Set([...prev, assignmentOpen])]); setAssignmentOpen(null); setSubmissionText(""); } }}/>}
              {activeView === "Badges" && <BadgesView progress={progress}/>}
            </>
          )}
          <footer className="footer-note"><span>GeekHub Skills Lab</span><span>Private team learning platform · Interactive prototype</span></footer>
        </div>
      </main>
    </div>
  );
}

function Overview({ progress, completed, onOpenCourse, onOpenAssignments }: { progress: number; completed: number; onOpenCourse: () => void; onOpenAssignments: () => void }) {
  return <><section className="stats-grid"><StatCard icon={<BookOpen/>} label="Learning paths" value="1" detail="Mandatory core course"/><StatCard icon={<CheckCircle2/>} label="Lessons completed" value={`${completed} / 5`} detail="Progress updates in this demo"/><StatCard icon={<ClipboardCheck/>} label="Practice assessment" value="1" detail="Formative knowledge check"/><StatCard icon={<Award/>} label="Badges earned" value="0" detail="Awarded after verification"/></section>
    <section className="dashboard-grid"><div className="panel learning-panel"><div className="panel-heading"><div><div className="eyebrow">YOUR LEARNING PATH</div><h2>Continue your development</h2></div><button className="text-button" onClick={onOpenCourse}>Open course <ChevronRight size={15}/></button></div>
      <button className="course-card course-card-button" onClick={onOpenCourse}><div className="course-icon teal-icon"><BriefcaseBusiness size={21}/></div><div className="course-content"><div className="course-meta"><span className="tag mandatory">MANDATORY CORE</span><span>5 lessons · approx. 110 min</span></div><h3>Sales Support &amp; CRM Fundamentals</h3><p>Build the sales support knowledge expected of every GeekHub team member.</p><div className="progress-track"><div className="progress-fill" style={{width:`${progress}%`}}/></div><div className="progress-caption"><span>{completed === 0 ? "Not started" : "In progress"}</span><span>{progress}% complete</span></div></div><ChevronRight className="course-arrow" size={19}/></button>
      <div className="course-card"><div className="course-icon purple-icon"><GraduationCap size={21}/></div><div className="course-content"><div className="course-meta"><span className="tag department">DEPARTMENTAL</span><span>Coming soon</span></div><h3>Department learning paths</h3><p>Role-specific learning will be assigned after the core pilot.</p></div></div>
    </div><div className="right-column"><div className="panel next-panel"><div className="eyebrow">YOUR NEXT STEPS</div><h2>Build your capability</h2><div className="next-step"><div className="step-icon"><BookOpen size={17}/></div><div><strong>Work through the five lessons</strong><span>Learn at your own pace</span></div></div><div className="next-step"><div className="step-icon"><ClipboardCheck size={17}/></div><div><strong>Try the practice assessment</strong><span>Check your understanding</span></div></div><div className="next-step"><div className="step-icon"><FileText size={17}/></div><div><strong>Complete practical assignments</strong><span>Demonstrate what you can do</span></div></div><button className="primary-button full-button" onClick={onOpenAssignments}>View assignments <ArrowRight size={15}/></button></div><div className="panel recognition-panel"><div className="recognition-icon"><ShieldCheck size={22}/></div><div><h3>Learning is not the same as certification</h3><p>Badges and certificates require authorised verification of demonstrated competencies.</p></div></div></div></section>
    <section className="bottom-banner"><div className="banner-icon"><Target size={20}/></div><div><strong>Learn together. Demonstrate capability. Grow professionally.</strong><p>GeekHub Skills Lab connects learning with the work we deliver every day.</p></div><span className="banner-motto">RESEARCH. REACH. RESULTS.</span></section></>;
}

function LearningView({ progress, completed, searchTerm, setSearchTerm, onOpenLesson }: { progress: number; completed: number[]; searchTerm: string; setSearchTerm: (s: string) => void; onOpenLesson: (id: number) => void }) {
  const filtered = lessons.filter((l) => l.title.toLowerCase().includes(searchTerm.toLowerCase()) || l.summary.toLowerCase().includes(searchTerm.toLowerCase()));
  return <><div className="panel course-overview"><div className="course-overview-top"><div><span className="tag mandatory">MANDATORY CORE</span><h2>Sales Support &amp; CRM Fundamentals</h2><p>Five lessons covering the shared CRM and sales-support practices expected across GeekHub.</p></div><div className="course-progress-ring"><strong>{progress}%</strong><span>complete</span></div></div><div className="progress-track large-track"><div className="progress-fill" style={{width:`${progress}%`}}/></div><div className="progress-caption"><span>{completed.length} of 5 lessons completed</span><span>Self-paced learning</span></div></div>
    <div className="section-toolbar"><div><h2>Course lessons</h2><p>Open a lesson to study the topic and mark it complete.</p></div><div className="search-field"><Search size={16}/><input aria-label="Search lessons" placeholder="Search lessons" value={searchTerm} onChange={(e)=>setSearchTerm(e.target.value)}/></div></div>
    <div className="lesson-list">{filtered.map((lesson) => <button className="lesson-row" key={lesson.id} onClick={()=>onOpenLesson(lesson.id)}><span className={`lesson-number ${completed.includes(lesson.id) ? "done" : ""}`}>{completed.includes(lesson.id) ? <Check size={17}/> : String(lesson.id).padStart(2,"0")}</span><span className="lesson-info"><strong>{lesson.title}</strong><span>{lesson.summary}</span></span><span className="lesson-duration"><Clock3 size={13}/>{lesson.duration}</span><ChevronRight size={18}/></button>)}{filtered.length===0 && <div className="empty-state">No lessons match that search.</div>}</div></>;
}

function LessonView({ lesson, completed, onBack, onToggle, onNext }: { lesson: Lesson; completed: boolean; onBack: () => void; onToggle: () => void; onNext: () => void }) {
  return <div className="lesson-page"><button className="back-button" onClick={onBack}><ChevronLeft size={16}/> Back to course</button><div className="lesson-heading"><span className="tag mandatory">LESSON {lesson.id} OF 5</span><h1>{lesson.title}</h1><p>{lesson.summary}</p><span className="lesson-duration"><Clock3 size={14}/>{lesson.duration} · Self-paced</span></div><div className="lesson-layout"><article className="panel lesson-content"><div className="eyebrow">LEARNING OBJECTIVES</div><h2>By the end of this lesson, you should be able to:</h2><ul className="objective-list">{lesson.topics.map((topic)=><li key={topic}><CheckCircle2 size={17}/>{topic}</li>)}</ul><div className="lesson-callout"><strong>Remember</strong><p>Good CRM practice is evidence-led. Record what you know, where it came from, when it was checked, and what remains uncertain. Never turn an assumption into a fact.</p></div><h2>Apply the idea</h2><p>Consider a fictional Kenyan organisation such as a school in Kitale, a trader in Kiminini, or a technology business in Nairobi. What information would help you understand its needs? Which details are verified, and which still need confirmation?</p><p className="muted-copy">This prototype currently uses sample lesson summaries and learning objectives. The approved full lesson text and facilitator resources will be loaded from the course repository in the content-integration phase.</p><div className="lesson-actions"><button className={`primary-button ${completed ? "complete-button" : ""}`} onClick={onToggle}>{completed ? <><Check size={16}/> Mark as not complete</> : <><CheckCircle2 size={16}/> Mark lesson complete</>}</button><button className="secondary-button" onClick={onNext}>Next lesson <ArrowRight size={15}/></button></div></article><aside className="panel lesson-sidebar"><div className="eyebrow">IN THIS LESSON</div>{lesson.topics.map((t,i)=><div className="topic-item" key={t}><span>{i+1}</span>{t}</div>)}<div className="sidebar-tip"><Sparkles size={16}/><p>Take notes as you learn. You will use these ideas in the practical assignments.</p></div></aside></div></div>;
}

function AssessmentView({ answers, setAnswers, submitted, setSubmitted, score }: { answers: Record<number,number>; setAnswers: (a:Record<number,number>)=>void; submitted: boolean; setSubmitted: (b:boolean)=>void; score: number }) {
  return <><div className="assessment-intro panel"><div className="assessment-icon"><ClipboardCheck size={22}/></div><div><span className="tag department">FORMATIVE PRACTICE</span><h2>CRM Fundamentals knowledge check</h2><p>Three sample questions to help you check your understanding. This is not a formal examination and does not issue a certificate.</p></div><span className="assessment-time"><Clock3 size={14}/> 5–8 min</span></div>
    {questions.map((q,i)=><div className="panel question-card" key={q.question}><div className="question-top"><span>QUESTION {i+1} OF {questions.length}</span><span>{answers[i] !== undefined ? "Answered" : "Not answered"}</span></div><h3>{q.question}</h3><div className="option-list">{q.options.map((option,j)=><label className={`answer-option ${answers[i]===j ? "selected" : ""} ${submitted && j===q.answer ? "correct" : ""} ${submitted && answers[i]===j && j!==q.answer ? "incorrect" : ""}`} key={option}><input type="radio" name={`q${i}`} checked={answers[i]===j} disabled={submitted} onChange={()=>setAnswers({...answers,[i]:j})}/><span>{option}</span>{submitted && j===q.answer && <CheckCircle2 size={16}/>}</label>)}</div>{submitted && <div className="explanation"><strong>{answers[i]===q.answer ? "Correct" : "Review this concept"}</strong><p>{q.explanation}</p></div>}</div>)}
    <div className="assessment-submit">{submitted ? <><div className="score-result"><strong>{score}/{questions.length}</strong><span>Sample practice score</span></div><button className="secondary-button" onClick={()=>{setAnswers({});setSubmitted(false);}}> <RotateCw size={15}/> Try again</button></> : <button className="primary-button" disabled={Object.keys(answers).length!==questions.length} onClick={()=>setSubmitted(true)}>Check my answers <ArrowRight size={15}/></button>}</div></>;
}

function FlashcardView({ index, setIndex, flipped, setFlipped }: { index:number; setIndex:(n:number)=>void; flipped:boolean; setFlipped:(b:boolean)=>void }) {
  const card=flashcards[index];
  const move=(n:number)=>{setIndex((n+flashcards.length)%flashcards.length);setFlipped(false);};
  return <div className="flashcard-page"><div className="flashcard-header"><div><h2>Quick knowledge review</h2><p>Use these cards to reinforce the key ideas from the course.</p></div><span className="tag mandatory">{index+1} OF {flashcards.length}</span></div><button className={`flashcard ${flipped ? "flipped" : ""}`} onClick={()=>setFlipped(!flipped)}><span className="flashcard-label">{flipped ? "ANSWER" : "QUESTION"}</span><strong>{flipped ? card.back : card.front}</strong><span className="flip-hint"><RotateCw size={14}/> Tap to {flipped ? "see question" : "reveal answer"}</span></button><div className="flashcard-controls"><button className="secondary-button" onClick={()=>move(index-1)}><ChevronLeft size={16}/> Previous</button><div className="dots">{flashcards.map((_,i)=><button key={i} aria-label={`Go to card ${i+1}`} className={i===index?"active":""} onClick={()=>move(i)}/>)}</div><button className="secondary-button" onClick={()=>move(index+1)}>Next <ChevronRight size={16}/></button></div><p className="muted-copy centered-copy">These are sample prototype flashcards. The complete approved 40-card set will be loaded during course integration.</p></div>;
}

function AssignmentsView({ open, setOpen, text, setText, submitted, onSubmit }: { open:number|null; setOpen:(n:number|null)=>void; text:string; setText:(s:string)=>void; submitted:number[]; onSubmit:()=>void }) {
  return <><div className="assignment-intro panel"><div className="assessment-icon"><BriefcaseBusiness size={22}/></div><div><h2>Practical assignments</h2><p>Apply what you learn through five practical tasks. Your work will ultimately be reviewed by an authorised trainer.</p></div><span className="tag mandatory">5 TASKS</span></div><div className="assignment-list">{assignments.map((a,i)=><div className="panel assignment-card" key={a.title}><div className="assignment-number">{String(i+1).padStart(2,"0")}</div><div className="assignment-body"><div className="assignment-meta"><span>{a.due}</span><span className={submitted.includes(i)?"status-submitted":"status-pending"}>{submitted.includes(i)?"Submitted in demo":a.status}</span></div><h3>{a.title}</h3><p>{a.detail}</p>{open===i && <div className="submission-box"><label htmlFor="assignment-response">Your response / submission note</label><textarea id="assignment-response" rows={4} value={text} onChange={(e)=>setText(e.target.value)} placeholder="Describe your approach or add a link to your work (demo only)."/><p>This local prototype does not upload files or send work to a trainer.</p><div className="submission-actions"><button className="secondary-button" onClick={()=>{setOpen(null);setText("");}}>Cancel</button><button className="primary-button" disabled={!text.trim()} onClick={onSubmit}>Save demo submission</button></div></div>}</div><button className="secondary-button assignment-action" disabled={submitted.includes(i)} onClick={()=>{setOpen(open===i?null:i);setText("");}}>{submitted.includes(i)?"Saved":open===i?"Close":"Open task"} <ChevronRight size={15}/></button></div>)}</div></>;
}

function BadgesView({ progress }: {progress:number}) {
  return <div className="badge-grid"><div className="panel badge-card locked"><div className="badge-art"><Award size={30}/></div><span className="tag department">IN PROGRESS</span><h3>CRM Foundations</h3><p>Recognises completion of the core learning path and the required knowledge and practical checks.</p><div className="progress-track"><div className="progress-fill" style={{width:`${progress}%`}}/></div><span className="badge-condition">{progress}% of lessons completed · verification still required</span></div><div className="panel badge-card locked"><div className="badge-art purple-art"><Star size={30}/></div><span className="tag department">NOT YET AVAILABLE</span><h3>Sales Support Ready</h3><p>Recognises demonstrated sales-support capability through an authorised practical assessment.</p><span className="badge-condition">Requires trainer verification</span></div><div className="panel badge-note"><ShieldCheck size={22}/><h3>Credentials are earned, not self-awarded</h3><p>Completing a lesson or practice quiz alone does not confer a badge or certificate. An authorised reviewer must verify the required evidence.</p></div></div>;
}

function StatCard({icon,label,value,detail}:{icon:ReactNode;label:string;value:string;detail:string}) { return <div className="stat-card"><div className="stat-top"><span className="stat-icon">{icon}</span><span className="stat-label">{label}</span></div><strong className="stat-value">{value}</strong><span className="stat-detail">{detail}</span></div>; }

export default App;
