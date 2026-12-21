# Garment master and fabric planning

The supplied master contains 24 women's categories, 16 men's categories, 13 kids' categories and 10 garment sets. The six existing prototype garments retain their original IDs. `backend/garment-catalogue.json` is the default catalogue source; `scripts/generate_garment_catalogue.py` generates Flutter defaults. Studio overrides are saved separately and synced using collection revisions. Defaults cost no Firestore reads until a studio customises them.

Open **More → Garment Master & Fabric Estimates**, or select an imported garment in **New Order → Measurements → Design & fabric planning**. Each set component has its own prefixed measurement fields and its own material lines. Expand “Fabric choices for each set component” to choose different main fabrics, widths and lining coverage—for example silk lehenga, brocade blouse and georgette dupatta. No adult measurements are substituted for children. Owners can create, edit, duplicate and deactivate templates, change measurement keys/labels, variants, workflow steps and stitching charges. Required estimation fields cannot be removed for their recipe. Set components are existing individual garment IDs; nested sets are not supported.

The provided categories/variants are defaults, not validated production cutting patterns. No stitching prices were invented: new templates default to “quote per order”. Workflow steps are configurable template metadata; order status continues to use the existing production statuses. Design attributes are recorded; selecting Bridal, a sleeve style or embroidery alone does not automatically change fabric quantities or add charges. Set the actual measurements, construction, fullness and layers.

## Inputs and units

Measurements are canonical inches in saved drafts/orders. The forms accept inches or centimetres and convert using 2.54 cm/in. Use finished garment lengths, body circumferences, actual bolt widths, and an independent lining/net/cancan width. Height and a label such as “36 size” are insufficient to infer hips, inseam, crotch, finished length or cutting layout. The app asks for those measurements rather than quietly inventing them.

Planning defaults: 150 cm shell, 140 cm lining, 150 cm net, 90 cm cancan; 10% cutting waste; 5% shrinkage; zero additional motif allowance. These values are editable studio planning assumptions, not textile-specific measured properties. Usable width excludes 4 cm total selvage. A shrinkage test and an approved pattern are needed for production purchasing.

## Version 1 rules

- Tops/blouses: two body panels sized from the largest relevant circumference plus ease; pack across usable width, add finished body length, seam/hem allowance and a separate sleeve length. Fullness is an explicit multiplier. Neck, bust and armhole fields support the measurement template but do not constitute a drafted sewing pattern.
- Trousers: two front and two back rectangles, using hip/thigh-based panel widths and crotch extension, packed into width-limited shelves. Each row needs one outside leg length plus 8 cm seams/hems. Add 25 cm for waistband/pockets. Inseam must be shorter than outside length. This deliberately conservative rectangle layout does not nest contoured pattern pieces.
- Circular skirts: inner radius = (waist cm + 4 cm ease) / (2π × fullness). Outer radius adds finished skirt length and 6 cm hem/seams. Pack bounding squares for the required quarter-circle sectors. If a quarter cannot fit the bolt, use an explicitly disclosed gored-panel fallback with extra seams requiring tailor approval.
- Panelled/gathered skirts: derive a target hem from hip circumference and the explicit fullness multiplier, then pack conservative panels with seam and waistband allowances. The selected construction must match the actual design.
- Dresses/jumpsuits: estimate bodice and lower section separately. Jumpsuits use leg-panel allowances. Drapes/dupatta/saree/stole/headwrap: specified finished drape length plus 8 cm hems; reject a finished width that cannot fit the bolt. The app does not silently add width joins.
- Lining: full or 50% partial shell allowance, increased for narrower lining width. This is an area-based allowance, not an independently drafted lining pattern.
- Net: number of full skirt layers × shell skirt allowance, conservatively adjusted for narrower bolts. Extra seams may be required; verify the net cutting layout independently.
- Cancan: tier strips, not copies of shell yardage. Tiers occupy the bottom portion of the skirt. Derive circumference at each tier's bottom, apply the gathering ratio and join allowance, then divide by the number of tier-height strips fitting across the cancan bolt. Reject tiers exceeding skirt length or bolt width.
- Interfacing: optional 25 cm planning allowance at 90 cm width. Border/lace: estimated hem perimeter plus 20 cm joining allowance, measured in linear metres. Buttons, zips, cups, thread and embroidery consumables require a separate notions list.

For each fabric line: `(cut length + extra motif allowance) × (1 + waste%) / (1 - shrinkage%)`, rounded UP to 0.25 m. The displayed upper end adds 15% planning uncertainty and rounds up again. The 15% is a transparent heuristic, not a statistically validated confidence interval. Do not combine or substitute quantities across different materials/widths.

## Example: pant planning, not a standard size chart

Assume a 36-inch waist, 42-inch hip, 40-inch outside length, 29-inch inseam, 23-inch thigh, regular fullness, no lining, 10% waste and 5% shrinkage. Version 1 estimates **3.00–3.50 m at 44-inch width**, versus **1.75–2.00 m at 60-inch width**. These measurements are illustrative; they are not inferred from a man's height. This is why “4 metres for size 36” should not be a universal fixed rule.

## Persistence and cost

Drafts store selected variant, design and fabric inputs. Confirmed orders snapshot the selected garment and every set component, preserving their measurements/workflow independently of later master edits. The saved material plan is recomputed by the version 1 client estimator from those snapshots. It is advisory and never changes price, reserves stock, creates a purchase, or deducts inventory. Estimating is local against cached templates and makes no API calls. Saving an order reads its chosen studio override and component overrides once within the existing order transaction. Custom template writes are owner-only; staff can read the master.

## Basis and limits

Geometry follows circle circumference/area and conservative width-aware rectangle packing. The practical need to check fabric width, pattern layout and nap is supported by these primary sewing references:

- Mood Fabrics, [Circle Skirt Calculator](https://www.moodfabrics.com/pages/circle-skirt-calculator).
- Sewing & Craft Alliance, [Working with Napped Fabrics](https://www.sewing.org/files/guidelines/4_218_working_with_napped_fabrics.pdf).
- Tilly and the Buttons, [Ten Things to Try if You Don't Have Enough Fabric](https://tillyandthebuttons.com/blogs/sewing/not-enough-fabric).

The CRAMA-specific panel widths, easing, cancan construction assumptions and margins are engineering planning heuristics, not certified tailoring rules. Fit, trains, asymmetric designs, embellishment placement, large motifs, embroidery borders, unusual widths, repairs and customer-supplied cloth still require a tailor-approved cutting plan. Formula version 1 must remain stable for saved plans; introduce a new version before changing deployed rules.
