# Mobile UI Design Specification

## 1. Design direction

A clean, compact mobile interface based on the supplied reference.

-   Minimal, modern, rounded visual language.
-   Pale lime/cream backgrounds with near-black text.
-   White surfaces and dark selected controls.
-   Clear typography hierarchy and consistent spacing.
-   Content-first layout: cards, labels, controls, and navigation should
    be the focus.
-   Photography is optional and secondary. Do not make large product
    images, image cutouts, or photo-led layouts a requirement.

## 2. Design tokens

### Colors

  Token              Value                      Usage
  ------------------ -------------------------- ---------------------------
  Background         `#E7F0C8`                  Main screen background
  Background light   `#F1F2D4`                  Alternate light surface
  Lime               `#C7D65A`                  Accent surfaces
  Lime dark          `#B6C832`                  Selected cards/highlights
  Accent text        `#789600`                  Highlighted text
  Primary text       `#17110F`                  Headings and body text
  Surface            `#FFFFFF`                  Cards and controls
  Muted text         `rgba(23,17,15,0.62)`      Supporting text
  Soft border        `rgba(255,255,255,0.78)`   Subtle outlines

Use flat colors. Avoid gradients, strong shadows, glass effects, and
unrelated accent colors.

### Typography

Recommended font: **Poppins** or a similar geometric sans-serif. The
exact original font cannot be confirmed from the reference.

  Role                         Size     Weight
  --------------------- ----------- ----------
  Main screen heading     32--36 px        700
  Card heading            24--28 px   600--700
  Section heading         17--19 px        600
  Screen/header title     18--20 px        600
  Body text               13--14 px        400
  Button/chip label       13--15 px   500--600
  Metadata                11--12 px        400

Use compact line heights (around 1.2 for headings and 1.4--1.5 for body
text). Avoid excessive letter spacing.

### Spacing and shape

Use a 4 px spacing scale: `4, 8, 12, 16, 20, 24, 32, 40`.

  Element                    Specification
  -------------------------- ------------------
  Screen side padding        18--20 px
  Section spacing            20--24 px
  Small control gap          8--12 px
  Large card radius          28--32 px
  Information panel radius   24--28 px
  Button/chip radius         Fully rounded
  Icon button                46--50 px circle
  Main action                54--60 px height

Shadows should be very subtle or omitted. Prefer spacing and surface
contrast to separate components.

## 3. Screen layout

Use a portrait mobile layout around **390 × 844 CSS px** as a starting
point. Respect top and bottom safe areas.

### Screen A --- Welcome

-   Full-screen lime background.
-   Large, centered heading near the top.
-   Short supporting text beneath it.
-   A simple central content area. It may contain an illustration, icon,
    abstract shape, or no image.
-   Wide translucent pill-shaped action near the bottom.
-   Keep the composition balanced and uncluttered; do not depend on a
    large photograph.

### Screen B --- Browse

-   Header row: circular menu button on the left; search and
    notification buttons on the right.
-   Large, left-aligned heading with one highlighted accent word.
-   Horizontal, scrollable category chips.
-   Section heading with a small trailing arrow.
-   One prominent rounded feature card. Build it around a title, short
    supporting label, and optional compact visual or icon.
-   Optional small bottom overlay for metadata and a favorite action.
-   Fixed bottom navigation capsule with four evenly spaced icon items.

**Feature card styling** - Lime surface. - 28--32 px corner radius. -
Clear title and supporting text. - Avoid oversized photography or
decorative image cutouts. - Use a simple icon/illustration only when it
adds meaning.

### Screen C --- Detail

-   Header row with back button, centered title, and favorite button.
-   Main content area with a compact icon, illustration, or neutral
    visual placeholder if needed.
-   White rounded information panel.
-   Panel hierarchy: small metadata label, prominent title, then a data
    row.
-   Data row can contain a quantity stepper on the left and a
    value/price area on the right.
-   Wide bottom action capsule with label on the left and a dark
    icon/action segment on the right.

## 4. Reusable components

### Circular icon button

-   46--50 px circle.
-   White surface, dark outline icon.
-   Icon size: 18--21 px.
-   No heavy border or shadow.

### Category chip

-   44--48 px high.
-   Fully rounded with 18--22 px horizontal padding.
-   Unselected: white background and dark text.
-   Selected: near-black background and white text.
-   Horizontal scrolling; do not wrap.

### Feature card

-   Full content width.
-   Lime background and 28--32 px radius.
-   Text-led layout with optional small icon or illustration.
-   Optional bottom metadata/favorite strip.
-   Clip content to rounded corners.

### Information panel

-   White background.
-   24--28 px radius.
-   18--22 px internal padding.
-   No heavy outline.
-   Use clear title and data hierarchy.

### Bottom navigation

-   White capsule, approximately 50--54 px high.
-   Four evenly spaced outline icons.
-   Active item uses a dark filled capsule/circle with a white icon.
-   No text labels.

### Primary action

-   54--60 px high.
-   Fully rounded.
-   White or near-black surface according to hierarchy.
-   Medium/semibold label and optional icon.
-   Entire control should be clickable.

## 5. Icon and interaction rules

-   Use one outline icon family, such as Lucide.
-   Keep icons around 18--22 px with consistent stroke weight.
-   Provide default, pressed, selected, and disabled states where
    relevant.
-   Favorite controls need active and inactive states.
-   Quantity controls need clear increment/decrement states.
-   Keep transitions subtle and avoid layout shifts.
-   Ensure touch targets are comfortably usable.

## 6. Responsive rules

-   Preserve the portrait-first layout.
-   Keep consistent horizontal padding.
-   Reduce heading size slightly on narrow screens rather than
    compressing everything.
-   Keep category chips horizontally scrollable.
-   Do not stretch cards excessively on taller devices.
-   Keep bottom navigation and actions above the safe-area inset.
-   Do not convert the design into a desktop dashboard.

## 7. Content and implementation constraints

-   Do not reuse any wording, product names, labels, prices, or branding
    from the reference image.
-   Use the application's actual content.
-   Keep content concise so the visual hierarchy remains intact.
-   Do not invent extra cards, sections, or controls.
-   Do not make photography a required part of any screen.
-   Build the three screens from shared tokens and reusable components.

## 8. Acceptance checklist

-   [ ] Three screens share one consistent design system.
-   [ ] Pale lime/cream palette and near-black typography are
    consistent.
-   [ ] Typography sizes and weights follow a clear hierarchy.
-   [ ] Cards, chips, buttons, and panels use consistent rounded
    geometry.
-   [ ] Browse screen has a scrollable chip row and bottom navigation.
-   [ ] Detail screen has a clear information panel and bottom action.
-   [ ] Welcome screen remains simple and balanced without relying on
    photography.
-   [ ] Images are optional supporting elements, not the primary layout
    structure.
-   [ ] Safe areas and responsive behavior are handled.
-   [ ] No unnecessary gradients, heavy shadows, or decorative UI.
