import {
  IS_UNRELEASED,
  RELEASE_NOTICE,
  RELEASE_NOTICE_LINK,
  RELEASED_DOCS_URL,
} from "../release";

export function ReleaseNotice() {
  if (!IS_UNRELEASED) {
    return null;
  }
  return (
    <div className="bg-blue-600/15 border-b border-blue-400/20 px-6 py-2.5 text-center text-sm text-gray-200">
      {RELEASE_NOTICE}{" "}
      <a
        href={RELEASED_DOCS_URL}
        target="_blank"
        rel="noopener noreferrer"
        className="text-blue-300 underline hover:text-blue-200"
      >
        {RELEASE_NOTICE_LINK}
      </a>
      .
    </div>
  );
}
