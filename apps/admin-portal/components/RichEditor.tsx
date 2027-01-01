'use client';

import Highlight from '@tiptap/extension-highlight';
import Image from '@tiptap/extension-image';
import Link from '@tiptap/extension-link';
import Placeholder from '@tiptap/extension-placeholder';
import TextAlign from '@tiptap/extension-text-align';
import Underline from '@tiptap/extension-underline';
import Youtube from '@tiptap/extension-youtube';
import { type Editor, EditorContent, useEditor } from '@tiptap/react';
import StarterKit from '@tiptap/starter-kit';
import {
  AlignCenter,
  AlignLeft,
  AlignRight,
  Bold,
  Code2,
  Heading2,
  Heading3,
  Highlighter,
  ImagePlus,
  Italic,
  Link2,
  List,
  ListOrdered,
  Minus,
  Quote,
  Redo2,
  Strikethrough,
  Underline as UnderlineIcon,
  Undo2,
  Unlink,
  Clapperboard as YoutubeIcon,
} from 'lucide-react';
import { type ReactNode, useEffect, useState } from 'react';

function Tool({
  on,
  active,
  title,
  children,
}: {
  on: () => void;
  active?: boolean;
  title: string;
  children: ReactNode;
}) {
  return (
    <button
      type="button"
      title={title}
      aria-label={title}
      aria-pressed={active}
      onMouseDown={(e) => {
        e.preventDefault();
        on();
      }}
      className={`rounded-lg p-1.5 transition ${active ? 'bg-navy text-white' : 'text-navy hover:bg-paper-2'}`}
    >
      {children}
    </button>
  );
}

const Sep = () => <span className="mx-1 h-5 w-px bg-line" aria-hidden />;

function https(url: string | null): string | null {
  const u = url?.trim();
  if (!u) return null;
  if (!/^https:\/\//i.test(u)) {
    window.alert('Please use an https:// link.');
    return null;
  }
  return u;
}

function Toolbar({ editor }: { editor: Editor }) {
  const c = () => editor.chain().focus();
  const i = 'h-4 w-4';
  return (
    <div className="sticky top-0 z-10 flex flex-wrap items-center gap-0.5 border-b border-line bg-white p-1.5">
      <Tool
        title="Heading"
        active={editor.isActive('heading', { level: 2 })}
        on={() => c().toggleHeading({ level: 2 }).run()}
      >
        <Heading2 className={i} />
      </Tool>
      <Tool
        title="Sub-heading"
        active={editor.isActive('heading', { level: 3 })}
        on={() => c().toggleHeading({ level: 3 }).run()}
      >
        <Heading3 className={i} />
      </Tool>
      <Sep />
      <Tool title="Bold" active={editor.isActive('bold')} on={() => c().toggleBold().run()}>
        <Bold className={i} />
      </Tool>
      <Tool title="Italic" active={editor.isActive('italic')} on={() => c().toggleItalic().run()}>
        <Italic className={i} />
      </Tool>
      <Tool
        title="Underline"
        active={editor.isActive('underline')}
        on={() => c().toggleUnderline().run()}
      >
        <UnderlineIcon className={i} />
      </Tool>
      <Tool title="Strike" active={editor.isActive('strike')} on={() => c().toggleStrike().run()}>
        <Strikethrough className={i} />
      </Tool>
      <Tool
        title="Highlight"
        active={editor.isActive('highlight')}
        on={() => c().toggleHighlight().run()}
      >
        <Highlighter className={i} />
      </Tool>
      <Sep />
      <Tool
        title="Bullet list"
        active={editor.isActive('bulletList')}
        on={() => c().toggleBulletList().run()}
      >
        <List className={i} />
      </Tool>
      <Tool
        title="Numbered list"
        active={editor.isActive('orderedList')}
        on={() => c().toggleOrderedList().run()}
      >
        <ListOrdered className={i} />
      </Tool>
      <Tool
        title="Quote"
        active={editor.isActive('blockquote')}
        on={() => c().toggleBlockquote().run()}
      >
        <Quote className={i} />
      </Tool>
      <Tool
        title="Code block"
        active={editor.isActive('codeBlock')}
        on={() => c().toggleCodeBlock().run()}
      >
        <Code2 className={i} />
      </Tool>
      <Tool title="Divider" on={() => c().setHorizontalRule().run()}>
        <Minus className={i} />
      </Tool>
      <Sep />
      <Tool
        title="Align left"
        active={editor.isActive({ textAlign: 'left' })}
        on={() => c().setTextAlign('left').run()}
      >
        <AlignLeft className={i} />
      </Tool>
      <Tool
        title="Align centre"
        active={editor.isActive({ textAlign: 'center' })}
        on={() => c().setTextAlign('center').run()}
      >
        <AlignCenter className={i} />
      </Tool>
      <Tool
        title="Align right"
        active={editor.isActive({ textAlign: 'right' })}
        on={() => c().setTextAlign('right').run()}
      >
        <AlignRight className={i} />
      </Tool>
      <Sep />
      <Tool
        title="Link"
        active={editor.isActive('link')}
        on={() => {
          const url = https(
            window.prompt(
              'Link (https://…)',
              (editor.getAttributes('link') as { href?: string }).href ?? '',
            ),
          );
          if (url) c().extendMarkRange('link').setLink({ href: url }).run();
        }}
      >
        <Link2 className={i} />
      </Tool>
      <Tool title="Remove link" on={() => c().unsetLink().run()}>
        <Unlink className={i} />
      </Tool>
      <Tool
        title="Image"
        on={() => {
          const src = https(window.prompt('Image address (https://…)'));
          if (!src) return;
          const alt = window.prompt('Describe the image (for screen readers and Google)') ?? '';
          c().setImage({ src, alt }).run();
        }}
      >
        <ImagePlus className={i} />
      </Tool>
      <Tool
        title="YouTube video"
        on={() => {
          const src = https(window.prompt('YouTube link'));
          if (src) c().setYoutubeVideo({ src }).run();
        }}
      >
        <YoutubeIcon className={i} />
      </Tool>
      <Sep />
      <Tool title="Undo" on={() => c().undo().run()}>
        <Undo2 className={i} />
      </Tool>
      <Tool title="Redo" on={() => c().redo().run()}>
        <Redo2 className={i} />
      </Tool>
    </div>
  );
}

/** Rich-text editor for blog posts and job descriptions. Emits HTML; the API sanitises it. */
export function RichEditor({
  value,
  onChange,
  placeholder = 'Start writing…',
}: {
  value: string;
  onChange: (html: string) => void;
  placeholder?: string;
}) {
  const [words, setWords] = useState(0);
  const editor = useEditor({
    immediatelyRender: false,
    extensions: [
      StarterKit.configure({ heading: { levels: [2, 3, 4] } }),
      Underline,
      Highlight,
      Link.configure({ openOnClick: false, autolink: true, protocols: ['https', 'mailto'] }),
      Image,
      Youtube.configure({ nocookie: true }),
      TextAlign.configure({ types: ['heading', 'paragraph'] }),
      Placeholder.configure({ placeholder }),
    ],
    content: value,
    editorProps: { attributes: { class: 'tn-prose min-h-[320px] px-4 py-3 outline-none' } },
    onUpdate: ({ editor: e }) => {
      onChange(e.getHTML());
      setWords(e.getText().split(/\s+/).filter(Boolean).length);
    },
  });
  // Load a different post's content when the value changes from outside.
  useEffect(() => {
    if (editor && value !== editor.getHTML()) editor.commands.setContent(value, false);
  }, [editor, value]);

  return (
    <div className="overflow-hidden rounded-xl border border-line bg-white focus-within:border-navy">
      {editor && <Toolbar editor={editor} />}
      <EditorContent editor={editor} />
      <div className="border-t border-line px-3 py-1.5 text-right text-xs text-muted">
        {words} words · about {Math.max(1, Math.round(words / 200))} min read
      </div>
    </div>
  );
}
