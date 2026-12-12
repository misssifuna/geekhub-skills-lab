
import { useEffect, useState, type ChangeEvent } from "react";
import {
  Camera,
  Check,
  CheckCircle2,
  ClipboardList,
  FileText,
  GraduationCap,
  LockKeyhole,
  LogOut,
  ShieldCheck,
  UserRound,
} from "lucide-react";
import { supabase } from "../lib/supabase";
import { useAuth } from "../contexts/AuthContext";

interface OnboardingProgress {
  handbook_read: boolean;
  code_of_conduct_acknowledged: boolean;
  orientation_completed: boolean;
}

const emptyProgress: OnboardingProgress = {
  handbook_read: false,
  code_of_conduct_acknowledged: false,
  orientation_completed: false,
};

export default function OnboardingScreen() {
  const { user, profile, refreshProfile, signOut } = useAuth();

  const [displayName, setDisplayName] = useState(
    profile?.display_name ?? "",
  );
  const [avatarPath, setAvatarPath] = useState(
    profile?.avatar_url ?? "",
  );
  const [avatarUrl, setAvatarUrl] = useState("");
  const [progress, setProgress] =
    useState<OnboardingProgress>(emptyProgress);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  const profileComplete =
    Boolean(profile?.display_name.trim()) &&
    Boolean(profile?.avatar_url);

  const completedCount =
    Number(profileComplete) +
    Number(progress.handbook_read) +
    Number(progress.code_of_conduct_acknowledged) +
    Number(progress.orientation_completed);

  useEffect(() => {
    let active = true;

    const loadOnboarding = async () => {
      if (!user) {
        setLoading(false);
        return;
      }

      const { data, error: progressError } = await supabase
        .from("onboarding_progress")
        .select(
          "handbook_read, code_of_conduct_acknowledged, orientation_completed",
        )
        .eq("user_id", user.id)
        .maybeSingle();

      if (!active) return;

      if (progressError) {
        setError("We couldn't load your onboarding progress.");
        setLoading(false);
        return;
      }

      if (data) {
        setProgress(data);
      } else {
        const { error: insertError } = await supabase
          .from("onboarding_progress")
          .insert({ user_id: user.id });

        if (insertError) {
          setError("We couldn't initialise your onboarding checklist.");
        }
      }

      setLoading(false);
    };

    void loadOnboarding();

    return () => {
      active = false;
    };
  }, [user]);

  useEffect(() => {
    let active = true;

    const createAvatarUrl = async () => {
      if (!avatarPath) {
        setAvatarUrl("");
        return;
      }

      const { data, error: urlError } = await supabase.storage
        .from("member-avatars")
        .createSignedUrl(avatarPath, 3600);

      if (!active) return;

      if (urlError) {
        setAvatarUrl("");
        return;
      }

      setAvatarUrl(data.signedUrl);
    };

    void createAvatarUrl();

    return () => {
      active = false;
    };
  }, [avatarPath]);

  const handleAvatarChange = async (
    event: ChangeEvent<HTMLInputElement>,
  ) => {
    const file = event.target.files?.[0];

    if (!file || !user) return;

    setError("");
    setMessage("");

    const allowedTypes = ["image/jpeg", "image/png", "image/webp"];

    if (!allowedTypes.includes(file.type)) {
      setError("Choose a JPEG, PNG or WebP image.");
      event.target.value = "";
      return;
    }

    if (file.size > 5 * 1024 * 1024) {
      setError("Your profile picture must be 5 MB or smaller.");
      event.target.value = "";
      return;
    }

    setUploading(true);

    const extension = file.type === "image/jpeg"
      ? "jpg"
      : file.type === "image/png"
        ? "png"
        : "webp";

    const newPath = `${user.id}/${crypto.randomUUID()}.${extension}`;

    const { error: uploadError } = await supabase.storage
      .from("member-avatars")
      .upload(newPath, file, {
        contentType: file.type,
        upsert: false,
      });

    if (uploadError) {
      setError("We couldn't upload your picture. Please try again.");
      setUploading(false);
      event.target.value = "";
      return;
    }

    const oldPath = avatarPath;

    const { error: updateError } = await supabase
      .from("profiles")
      .update({ avatar_url: newPath })
      .eq("id", user.id);

    if (updateError) {
      await supabase.storage.from("member-avatars").remove([newPath]);
      setError("The picture uploaded, but your profile couldn't be updated.");
      setUploading(false);
      event.target.value = "";
      return;
    }

    setAvatarPath(newPath);

    if (oldPath && oldPath !== newPath) {
      await supabase.storage.from("member-avatars").remove([oldPath]);
    }

    await refreshProfile();
    setMessage("Your profile picture has been updated.");
    setUploading(false);
    event.target.value = "";
  };

  const saveDisplayName = async () => {
    if (!user || !displayName.trim()) {
      setError("Please enter your display name.");
      return;
    }

    setSaving(true);
    setError("");
    setMessage("");

    const { error: updateError } = await supabase
      .from("profiles")
      .update({ display_name: displayName.trim() })
      .eq("id", user.id);

    if (updateError) {
      setError("We couldn't save your display name. Please try again.");
      setSaving(false);
      return;
    }

    await refreshProfile();
    setMessage("Your display name has been saved.");
    setSaving(false);
  };

  const checklist = [
    {
      title: "Complete your member profile",
      description:
        "Add your display name and a profile picture.",
      complete: profileComplete,
      icon: UserRound,
    },
    {
      title: "Read the GeekHub team handbook",
      description:
        "This step will open when the official handbook is published.",
      complete: progress.handbook_read,
      icon: FileText,
    },
    {
      title: "Read and acknowledge the code of conduct",
      description:
        "The official code of conduct and acknowledgement will be provided here.",
      complete: progress.code_of_conduct_acknowledged,
      icon: ShieldCheck,
    },
    {
      title: "Complete onboarding orientation",
      description:
        "Your orientation materials and completion activity are not yet available.",
      complete: progress.orientation_completed,
      icon: GraduationCap,
    },
  ];

  if (loading) {
    return (
      <main className="auth-page">
        <section className="auth-card">
          <h1>Preparing your onboarding…</h1>
          <p>Please wait while we load your progress.</p>
        </section>
      </main>
    );
  }

  return (
    <main className="onboarding-page">
      <header className="onboarding-header">
        <div className="auth-brand">
          <div className="auth-brand-mark">G</div>
          <div>
            <p className="auth-brand-name">GeekHub Solutions</p>
            <p className="auth-brand-caption">Skills Lab</p>
          </div>
        </div>

        <button className="secondary-button" onClick={() => void signOut()}>
          <LogOut size={16} /> Sign out
        </button>
      </header>

      <div className="onboarding-content">
        <section className="onboarding-welcome">
          <p className="eyebrow">MEMBER ONBOARDING</p>
          <h1>Welcome to GeekHub Skills Lab</h1>
          <p>
            Let's get your member profile ready and guide you through
            the essential steps before your learning workspace is opened.
          </p>
        </section>

        <section className="onboarding-progress panel">
          <div className="onboarding-progress-heading">
            <div>
              <p className="eyebrow">YOUR PROGRESS</p>
              <h2>{completedCount} of 4 steps completed</h2>
            </div>
            <strong>{Math.round((completedCount / 4) * 100)}%</strong>
          </div>

          <div className="progress-track">
            <div
              className="progress-fill"
              style={{ width: `${(completedCount / 4) * 100}%` }}
            />
          </div>
        </section>

        <section className="panel onboarding-profile">
          <div className="onboarding-section-heading">
            <div className="onboarding-section-icon">
              <UserRound size={20} />
            </div>
            <div>
              <h2>Your member profile</h2>
              <p>Your email address is managed by GeekHub administrators.</p>
            </div>
          </div>

          <div className="onboarding-profile-body">
            <label className="avatar-upload" htmlFor="member-avatar">
              {avatarUrl ? (
                <img src={avatarUrl} alt="Your profile" />
              ) : (
                <UserRound size={34} />
              )}
              <span>
                <Camera size={15} />
              </span>
            </label>

            <input
              id="member-avatar"
              type="file"
              accept="image/jpeg,image/png,image/webp"
              onChange={handleAvatarChange}
              hidden
              disabled={uploading}
            />

            <div className="avatar-upload-copy">
              <strong>{uploading ? "Uploading picture…" : "Profile picture"}</strong>
              <span>JPEG, PNG or WebP · Maximum 5 MB</span>
            </div>
          </div>

          <div className="onboarding-form-field">
            <label htmlFor="member-display-name">Display name</label>
            <input
              id="member-display-name"
              value={displayName}
              onChange={(event) => setDisplayName(event.target.value)}
              placeholder="Enter your preferred display name"
              maxLength={100}
            />
          </div>

          <div className="onboarding-form-field">
            <label htmlFor="member-email">Email address</label>
            <input
              id="member-email"
              value={profile?.email ?? ""}
              disabled
              readOnly
            />
          </div>

          <button
            className="auth-submit onboarding-save"
            onClick={() => void saveDisplayName()}
            disabled={saving || !displayName.trim()}
          >
            {saving ? "Saving…" : "Save profile"}
          </button>
        </section>

        <section className="panel onboarding-checklist">
          <div className="onboarding-section-heading">
            <div className="onboarding-section-icon">
              <ClipboardList size={20} />
            </div>
            <div>
              <h2>Getting started checklist</h2>
              <p>Complete each requirement as its materials become available.</p>
            </div>
          </div>

          <div className="onboarding-steps">
            {checklist.map((item, index) => {
              const Icon = item.icon;

              return (
                <div className="onboarding-step" key={item.title}>
                  <div className={`onboarding-step-number ${item.complete ? "complete" : ""}`}>
                    {item.complete ? <Check size={17} /> : index + 1}
                  </div>

                  <div className="onboarding-step-icon">
                    <Icon size={19} />
                  </div>

                  <div className="onboarding-step-copy">
                    <strong>{item.title}</strong>
                    <p>{item.description}</p>
                  </div>

                  {item.complete ? (
                    <CheckCircle2 className="onboarding-step-status" size={20} />
                  ) : index > 0 ? (
                    <LockKeyhole className="onboarding-step-status" size={18} />
                  ) : null}
                </div>
              );
            })}
          </div>
        </section>

        {error && <p className="auth-error" role="alert">{error}</p>}
        {message && <p className="onboarding-success" role="status">{message}</p>}

        <section className="onboarding-notice">
          <LockKeyhole size={20} />
          <div>
            <strong>Your learning workspace is not active yet</strong>
            <p>
              Completing onboarding does not automatically activate your
              account. A GeekHub administrator will review your onboarding
              and activate your membership when the required steps are complete.
            </p>
          </div>
        </section>
      </div>

      <footer className="auth-footer">
        Research. Reach. Results. <span>·</span> GeekHub Solutions
      </footer>
    </main>
  );
}
