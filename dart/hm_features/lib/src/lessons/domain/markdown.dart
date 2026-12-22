/// Lesson markdown now lives in hm_design (parser and renderer together), so the app's lesson
/// reader and Desk's lesson previews read a lesson the same way. Re-exported here so existing
/// imports keep working.
library;

export 'package:hm_design/hm_design.dart'
    show
        MdAlign,
        MdBlock,
        MdBullet,
        MdCallout,
        MdCalloutKind,
        MdHeading,
        MdImage,
        MdNumbered,
        MdParagraph,
        MdSpan,
        MdTable,
        contentsOf,
        parseInline,
        parseMarkdown,
        plainText;
