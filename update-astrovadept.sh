#!/usr/bin/env bash
# ASTROVA DEPT. update: shop, bag, checkout, menu and catalog admin, footer changes, admin page.
# Includes the earlier footer updates, whether or not you ran them.
# It never commits or pushes.
set -euo pipefail
fail() { echo "ERROR: $*" >&2; exit 1; }

[ -f frontend/package.json ] && [ -d .git ] || fail "Run this from the astrova-dept folder."
[ "$(git branch --show-current)" = "dev" ] || fail "Switch to dev first: git checkout dev"

# Stop before writing anything if a file differs from every version I know about
check() { # path, then each acceptable version ("-" means the file doesn't exist)
  local path="$1" now="-" ok
  shift
  [ -f "$path" ] && now="$(git hash-object "$path")"
  for ok in "$@"; do [ "$now" = "$ok" ] && return 0; done
  fail "$path has changes I haven't seen. Send it to Claude; nothing was modified."
}
check ".gitignore" e4998174a0ed4ec200a30370fc079fd28da47011 13c7e4c80404058149dda6eff0bad9258fc9cbc1 cf0868811727f5414f75c7506ae1b41208f08ba0
check "backend/README.md" ce5770cef55d281f7c8cb7a5e75a1946924140b8 12fdea94f60b455f6275035f1226b0becb5df7ba 6005e0e1236e2442435edf35e2a8bdc18ecb6df1 0324a3ac09c6c57399ffc1a489966c0e766056d0 ab0e8614614651a5bcb810efde0936ce1b3c7114 4d0c39e16a66b5f7698bb32cdbbdc4dcbca895a7 5dd73f358189c90c713558325d411cb7bf7b015c
check "backend/app/catalog.py" - 79d5c9381b4e6fe3a24aad91f691661a8cf8ad54 37958ae1771ac3f1a72b9f86ea309ebdf08d6336 12264a9403db6639e001b0b664f0e8dd9e7c660a aa5f2535f82bfa6858a2836974a4d8e7d4fae2d9
check "backend/app/checkout.py" - fa24dcd23f2dc1a415471ea4acf7772affeceebc 12f63149c0627a80446c9d007f948e1ef67e5d89
check "backend/app/config.py" 1ab57551e479092745083bf3634ab0a67d40e560 ca2d462606b13e21dae183c5edf949475f614886 e3bd7256efd065be2976dc512f847db94bd7ec58 3ad26c87c80ee47ade4ec2b610aa7c1c7d8fba1f c8ad62f3ff556b436cf0a52614c5d3c37a2a477d
check "backend/app/errors.py" 41c17efa09e2c72ba76c67f52b97c84c9b059e5f 9a41bcedf7d0e65e1db5f02253264e592c5d4a8d 82294b612ec302f2ca900122dfe56c1a4420e488 70e5e3522c8065b7ff9d1b56799cfdbf212553db
check "backend/app/images.py" - b0b52e02a521e3ec38e14b4d0176e9d27176db8c 8de2bf101d4143a5f0c5211b404b1b32d09b8872
check "backend/app/main.py" 052eaf90c361dfc36b17430aaa02c87f4f231c79 6f5b5cb39a384f1fff5fbd9a08108ceeadace3e9 4a9dbe3d637c29c3ee96a468bc068013ac88840a 26b63431d999dc3173ca98f317bcbdffbc1d5482 8ccb5ee4c66809c92138e0cb813fa7869c7dcebb e1543fb1291217403c667fb8c5ccf4f791781e18
check "backend/app/metrics.py" - 860404e4d027151d20a7018b892e22097c54420c
check "backend/app/payments.py" - d4f18bc35daf674cd66a6513018a6467f339f14a
check "backend/app/products.py" - 42539e6da0e20fee893d47f624241f44c5d36f3e fcd3f972928ed2976a6a7b393e1130b8f2993842 7310966b87ffafb9e7e0eaf4179c1e14f1a71d8e aaf805143c6c39c93859fe053e6cfc0447973734
check "backend/app/schemas.py" - 50c7cd759d303e329f37f1ceee7e0a31e1e9b495
check "backend/app/security.py" - 8a4f851f123ee5687867582497409fac5d93755b 850eafb796ef93e71c8a3842288ba842164ba1ad
check "backend/app/subscribers.py" - 792abe8ad853e9f726ceec9531fce6826ac6a063 c0cb4b4b2f5c3f1de82d752226b073705509d756
check "backend/requirements.txt" 5c9abf0023c03e62036cfedba6ebf85275537531 2e91c2968491a4a5e5a39dff8a2b0e284d593032 bbf88c2b937af4b687f4d3be67809d97a478e14d
check "backend/tests/test_admin.py" - 81df6f56eb981ed31ddd02b7bbffa61c4376190a 396ea3f26b5479bb00340bac4ecb715162634916
check "backend/tests/test_catalog.py" - 39fa4cca78ef030fda32b40b0cdb5e4b95d85d62 0f033f20b930755c6f502ebd6e84264dcaae1342 6c0e223dfe6b54a4b736e6529218dd7a675eeca2 1b4415a2881144b170d3f0519871fda4acc30587
check "backend/tests/test_checkout.py" - 568781597f06762302f125cd0a312b0b30730814 c098eeee2aa206abaf7b0df471d26816404e72a2
check "backend/tests/test_subscribe.py" - de31447827cb94fd47e805c2cd8e36d71c276837
check "frontend/package.json" d954fab712ede8786872b99167a378791d02fc42 124c20a32062302493e13c384093eee5e1bb507b
check "frontend/src/App.test.tsx" bf5fd0b45a624370dd8f1ae71943825f53a7c6e4 a5847570c20dabd0bbeda3701ec7987395286268 9d271f0236870e49c324ea670eb8f81af31ce69c 838d8c95c0d9b3a704f54feeab615af444b6522a
check "frontend/src/App.tsx" 5f8dfaf2abd33fa503811ea5404f1f77c2e07f7b 81e6a489e7f1de765beec310659b9c8eade389c8 81e454b64fab2a6439e09f8d4f1cabd81d53268b 57d62fd7a7ec7ec4302c1a7aefcf8d159185b9b8 2065ea2399767a1faeb4d648ee5e73a67df07fca 19aad5ec504765ee168b9e04b3cecf5fd443b2f9 0bb9d7b9958d3b153b2d8bc0f562052adfde9395 aab1322d4ab6ae98124a8baf8b844eb905b6f3e2 c2bb07ebfcb63fccdd78862838186e3d772da8fe
check "frontend/src/api/admin.ts" - 058764c737ea89209239d0885882b820dca60aed a1fab86168ead0d1350087631ebb921f1c3438c9
check "frontend/src/api/checkout.test.ts" - 4dda5f4e22c41cccf73d536d1f1019d7e5bdf515
check "frontend/src/api/products.ts" - 8361a98fbd2700c6397310dea5afb45240b28ef5 867b5a76ce74840a47b607d27fd6ba3d373be2d1 e4db4179e0ba79050a971f07c171f10a01c47042 0c0e79e6cea20fff8e52b11a0f5407caa80e7cfd
check "frontend/src/api/subscribe.ts" - 93b44523002e03b00a5cc75bb285393e9eb6d7b4
check "frontend/src/assets/galaxy-horizontal-still.svg" - feaa413987674aea6e0b687126930a3cffd8b9d7
check "frontend/src/assets/galaxy-horizontal.svg" - 5db3a8dcfab0bb86cf6c6536c6cec1cc26619766 c6310ce612033fc100833f762965f539cadce872
check "frontend/src/assets/galaxy-vertical-still.svg" - e4e94dacb3411e31d3d3b490144486a8732a8175
check "frontend/src/assets/galaxy-vertical.svg" - bd649df8f2c02b48b7628402f0072c3b15e8c175 a902b93e25347bed9dfed2741a4e682b56198e67
check "frontend/src/assets/hero/README.md" - bd05bc24cdb02561e310031dd9cb943c6a84e80b
check "frontend/src/assets/mockup-galaxy-tee.webp" - 492f43173c2c229078f3045340b2db9cf898083f
check "frontend/src/assets/mockup-hat.webp" - 982e0df6b40e6a7db064e8106e7e04d53e1f199b
check "frontend/src/assets/mockup-soul-tee.webp" - be6342fac5ec31d05981d404af7e6d65884b9194
check "frontend/src/assets/shirt-front-back.webp" - be6342fac5ec31d05981d404af7e6d65884b9194
check "frontend/src/assets/wordmark.svg" - a277c25f6cc8978cf1d21516073fd53aece173b3
check "frontend/src/assets/wordmark.webp" 492b2f074f705e7670a330cc67da3a3fc2af2104 -
check "frontend/src/cart.ts" - d659aa52cb39c1e6d9c5d7265384c064099abc8b
check "frontend/src/components/AdminHeader.tsx" - 3c3f6b2fd83c440be9cd0278028aa88d00368210 b432d5fb84aa3be1b04de278a07ccb576704ba7c
check "frontend/src/components/BagLink.tsx" - 94d08e278218e5b42cc3761c9cbf1c964fb47c97
check "frontend/src/components/ColorField.tsx" - 25c255802b894df213bfb2f12c7c2cc7bafb578d
check "frontend/src/components/DesktopNav.tsx" - ad3201e3ba9f8c4ac90ca332268e1e5d39fa8bab
check "frontend/src/components/Footer.test.tsx" - 58b0a65fd5ff9edf37021b8fe440c634f818a350 7d763de4fad1959b8cc13c5be2c9fb5e90b7a4ba c6a3daf7b66ceb5788c6e892fa92a923574b84a5 532a11d0bdeb6a85f7d1c1b7f344c2860b315712 ec06ca8de8eaaee9398b667105be05e0c0be4d63
check "frontend/src/components/Footer.tsx" - 759d675c8b52086498ce7d4307d3d76d24e2fb4e 2d9a8fbb285602307017045a75cceb3b3c4270bc 8f6c8ff92b3a131631b4f19cc96e2fe189079578 31c1a5084ace7d8f978585a7c04b230eae94f054 9ee2b81729e394ac1bac1860ebe3c8b105eca1d0 023cdf9827e334b719f42b7bdd5843d1167ce62f 0e75f5ba4436f36d70a671e3a882195aa769df43
check "frontend/src/components/Header.test.tsx" - 3f447a5133fa0483ce938aaa35f92118bc93623d
check "frontend/src/components/Header.tsx" - 3aaad1c0a6d414566fa39a9121fd16ec69005c65 633d4a8b0441060bde4bc9cb9a4526f0408e0b9c
check "frontend/src/components/HeaderSearch.tsx" - 06727182e55e5f7e8040a3c10efb2273d5fd744e 21644b1e03ebba08d45fb6905d298d37ae56f39f
check "frontend/src/components/Hero.tsx" - 5a919e4c6f7f4488a3b0cc99790c32a920057b50 2cea39a785f39d796a1466cbe4e945c504f1facb 56014f123aa67a8edb2bd00a63f393d05a9c370b ff1ea9166eb1c8e5449caec9b3f54e36d026fa15
check "frontend/src/components/Menu.test.tsx" - b027a41922590a41ceb51bd18116650d16dd0cd7 f7a1e593541e74a5900b662d4152abd28d44c992 9eeb77dc3cbbf98fe47139b309b1b429b2fcb6e6 ff4d602bf8fe76869c97d17c345bec0ac95088c4
check "frontend/src/components/Menu.tsx" - 310121a4bf62e16279f91db82998b0da1c96727f 60bce27685ec5224d71fb5b8c353cef0d1ce70d1 6c61f16aac19a7f3d51f24b86580aefc6f7f1b07 3ea33697e770ace1f219e5e33f729b1bf6b6091c 4bfa624dc5006c02f13fca77ca04f60f48a4f60c
check "frontend/src/components/PhotoPicker.tsx" - 444f68f7e79c5b1ddd0da7b718055e8a4ff88a1b 34e1b934ae09b1fa7f7223c0c3a51276a6f2349a
check "frontend/src/components/ProductPreview.tsx" - fee82cfc30862510acb818f7951cd0dee8ce9d61 63dbc7a46d7228ae4e285f5bfe38533dfb6f5e43 845f06c8be44d40701c6f1d16bc976d4cba5b55b
check "frontend/src/components/SearchForm.tsx" - c41af8ce89448b2d0761d74ba46a38863033860f 6e36bc4ca9593f3b84543ca79559b925bc786322
check "frontend/src/components/Showcase.test.tsx" - eae184de5fb2bb167e6a44d0fe8eab2b2e9aa4eb
check "frontend/src/components/Showcase.tsx" - b645d5936381918447530f60b84e74b2fe7a2fd4 80b725b02cfc4435370ee79fa0b787c369003195
check "frontend/src/components/SignupForm.tsx" - 0f6b7671a04ecd60894f3f50c275b37a8bf4a1e6 68288f3beb95bd5472ed2d92be1452696beb6ab0 24b23d04550d63882001d8d7ca2d392b9178255a
check "frontend/src/components/usePhotos.ts" - 941a05680d56e1b5505a2887f213f9f671983c9e 3340b0b908b91bcc842bf98e613d4cde4b1bce28
check "frontend/src/components/useReveal.ts" - 5c37c9aa80d23edcdf347b40e9004c979c1ae6fa
check "frontend/src/main.tsx" 6ec251fa6dc856480c31d4a8950c462083bef13d 6ad207861911c5a7d2ca6024adce1f4525ff81ee
check "frontend/src/navigation.ts" - eaba515f0c70e4ec0cd82cb274a97cef08ac9aab 1c9e3a0e4070977e17eda50ab570d0acebb7ce15 6566e85c102a6eeed692351bc6e997201eec0e68
check "frontend/src/pages/About.test.tsx" - d39e5fe62bb11709e6f80e3a94c2ab7992d74b78
check "frontend/src/pages/About.tsx" - 6b84cde002cbdbb9e78cc894c58b4e1674ac6e9b
check "frontend/src/pages/Admin.test.tsx" - 339c31fdf1ce6b46b19aa356d87e2d92fb92db91 237c244ec818ce9cb59ba48b08a44e3a8244a3a9 31bb4f23c47c1f7e408f54e3e93804fb12069d21
check "frontend/src/pages/Admin.tsx" - 1dd8a02c05f9b91210e5c86ff8ad3922d194a105 93f000889974c2dabb61fec7ee2080711ba56174 a869448b0bbc96b02ceb1402bea5a74e866d09bf
check "frontend/src/pages/Cart.test.tsx" - 0154660e9731e669212b67563ed252bd934dc418 76c07f387dbe1de5dac936edfd99e115cd79ff0b
check "frontend/src/pages/Cart.tsx" - 7743528ee0f84873e8280a00ef250ba89e52aafc 344a00e964644db3cd1ec86175e1bdcbb73c65bb 858bdc79601e7568379fead072a97df58c2d0813
check "frontend/src/pages/CheckoutSuccess.tsx" - ad91a31e441d796cda49ac4c76d55b9c07d715ae
check "frontend/src/pages/CollectionsEditor.test.tsx" - c81a439cf0859bfcbf74a0773d691f0335893eef
check "frontend/src/pages/CollectionsEditor.tsx" - c97a4260dd4a271c24797fafaf5032c633d83137
check "frontend/src/pages/EditInventory.test.tsx" - fb4347dbe4f0bbf85521b2bf81c1b73a3f3cddab b33625ee7cfca2b25d99c814ec03fb36e42e21d5
check "frontend/src/pages/EditInventory.tsx" - c92ba47e88940dad145a8c01fadd716e2eb0bf4f 984a95fec788fe69d23765c356f9d04e14b862c9 cecce36a651837ca7cade86954894a983b6afdc9
check "frontend/src/pages/ManageCatalog.test.tsx" - 7180e335a7594b366b2b7593d780f070b2cdadc4 430e33cc8a8ff0664f2e27324404b412669f7c24 e649b495a697ea0dee00c41d430f627106ca5c3f e00e059cda26cc4873c3e9773d76405c0fcbec80
check "frontend/src/pages/ManageCatalog.tsx" - 7d400fc1fccca4533dd76bb974b82d1832d53440 9597544acdfd41a8d750488c46ce6564e852039b d2d6b4635912be075ec60b215de7714b46d49636 0f6c1003e9ca1fde8ba6d4863975400e742084d3
check "frontend/src/pages/ProductPage.test.tsx" - 6e475e51d438b4a54bbfaf18d9dfe11c0d81d9d3 942c9ed23bfc50a0012db38b3aee75ca9fceb8ef
check "frontend/src/pages/ProductPage.tsx" - ddeb6566aae96f85abf07113f235c9526a24d742 123c32c0b5b1f4e6e6cd022bf95ef9ab7e8b1d77
check "frontend/src/pages/SavedPhotos.test.tsx" - 2e96d86d78a2c9cacdf5eb1780f87f32c5bcfff5
check "frontend/src/pages/SavedPhotos.tsx" - edb88f09a3949bc63ca7ecd0005a901745a945de
check "frontend/src/pages/Shop.test.tsx" - 74c61ec5c93a281ec4176bac6e9af2dba321fb3d 928455da214d5af92b8f879d72bd971cfe355cac 76cbc1a067194c50d8f4f294330e19cc31055f67 4e4551ff91fc16fc8ba42ffc055193edc39a28f9 239519d0c312adf6a1a5fb2b59343c2da37a630b 8ea97ce777a7063d8a90b5d6bccea3a68237e312
check "frontend/src/pages/Shop.tsx" - d70118d645098a4ecf8d221ca63c2a501f5d3c07 fb327c4b0d37d413489e54af18fd3d1c7df9c9e2 23d7f28cf358f8061cda569aefdcad9dedd8819e dddb3506d48724beb600194e202c1d8b404e5ea0 acbda9e0e1c60bd8cb1e36c8dbaea7d42c3473ba 89dd69e1cce45708bdc546940f65b8cadf8de81a
check "frontend/src/pages/adminViews.ts" - ae067ae420719342cda7c292c970babec37fca00
check "frontend/src/preferences.ts" - 1e7cbb3bf01ad20aeac81d40be983e64fc2dd8f9
check "frontend/src/styles.css" 15bcf015c0a566f002bfa3f3fb25b1e96641d4c9 220466c88a06e50f2949d2f4969f8daa08ffc78f 0fd6c9710ba0dd95681bb3942dadaad8bbbd98e9 483aa6286e572e2700bca977f40a730d29f03243 833fe1f3e75166184078b631301b2822ed2ce797 ed80d08f81533676e9ee09afcc9958a2b6847ade 15430229d395e1c0b6c41c495d820479faeb3ffb bbad99ab8a067b5b4643e52ec65ec4732cd77332 ceb464d95ff00d70900310f95de54d5103aefe00 d66d5ef23e07d7258a02e511e3cd91478346bad8 90dad2ed6e13911e9ba764586aeb2dbcad8800d2 7aae602a0bf35102b3a6caab8ffbd935d423a2d3 aaa56b19d7a4b70a2fb36ad06240073f2e9a5b9c e9cf6c311eab51202e4abc3c47b448386972a17e 570dc204e9151ff73fe76db7ab95963538056e8b
check "frontend/vite.config.ts" 48cdfc7240e96a2273065e4d13ffe38f1a759abf a0f195aae042a34c122bd284272bc8f7cfa8a62a

echo '==> Writing files'
mkdir -p backend backend/app backend/tests frontend frontend/src frontend/src/api frontend/src/assets frontend/src/components frontend/src/pages

cat > .gitignore <<'ASTROVA_EOF'
# Secrets never go in git
.env
.env.*
!.env.example
# Python
.venv/
__pycache__/
.pytest_cache/
# Node
node_modules/
dist/
*.tsbuildinfo
# OS
.DS_Store
# Local signup database: holds real email addresses, never commit it
*.db
# Delivery scripts are run once, not part of the project
setup-*.sh
update-*.sh
# Product photos uploaded through the admin panel (local development only)
uploads/
ASTROVA_EOF

cat > backend/README.md <<'ASTROVA_EOF'
# ASTROVA API

```bash
cd backend
source .venv/bin/activate          # Git Bash on Windows: source .venv/Scripts/activate
uvicorn app.main:app --reload      # http://127.0.0.1:8000/health
pytest
```

Newsletter signups are saved to `backend/subscribers.db` in development (not committed).
Signups are switched off in production until a real database is added.

## Admin page

Open http://localhost:5173/admin. For now, any password signs you in on your own computer.
To require a specific one, set it before starting the server:

```bash
export ASTROVA_ADMIN_PASSWORD='choose-something'
```

Outside local development the admin stays closed unless a password of 32 or more
characters is set. Replace this with real accounts before going online.

## Catalog

Add products at http://localhost:5173/admin under **Manage Catalog**. In development they are
saved to `backend/catalog.db` and photos to `backend/uploads/` (neither is committed).
**Photos by color:** upload photos under each color, when adding a product or later under Edit
Catalog and Inventory. The first photo of a color is what shoppers see when they pick it.

**Collections:** create them under Manage Catalog; rename them and add or remove products under
Edit Catalog and Inventory. A product is in one collection at a time, and only collections with
products appear on the shop's Collections page.

The catalog is switched off in production until a real database and S3 are added.

## Checkout

Payments use Stripe Checkout. Copy your **test** secret key from the Stripe dashboard, then in
the server's terminal:

```bash
export STRIPE_SECRET_KEY=sk_test_...   # never commit it
```

Test card: 4242 4242 4242 4242, any future date, any CVC. Paid orders appear in the Stripe
dashboard; the site does not keep its own order records yet (that needs a Stripe webhook).
ASTROVA_EOF

cat > backend/app/catalog.py <<'ASTROVA_EOF'
"""Catalog routes: anyone can browse, only the admin can change."""
import logging
from collections.abc import Callable

from fastapi import APIRouter, Depends, Request
from fastapi.responses import FileResponse
from pydantic import ValidationError
from starlette.concurrency import run_in_threadpool
from starlette.datastructures import UploadFile

from app.errors import InvalidInputError, NotFoundError, ServiceUnavailableError
from app.images import MAX_BYTES, MAX_IMAGES, ImageStore, process_image
from app.products import (
    Category,
    CollectionChoice,
    CollectionName,
    CollectionRename,
    Department,
    Product,
    ProductInput,
    ProductStore,
    ProductUpdate,
    match_color,
    new_product,
    updated_product,
)

logger = logging.getLogger("astrova")
MAX_REQUEST = MAX_IMAGES * MAX_BYTES + 64 * 1024  # all photos plus the text fields


def catalog_router(
    products: ProductStore | None,
    images: ImageStore | None,
    require_admin: Callable[..., None],
) -> APIRouter:
    router = APIRouter()

    def stores() -> tuple[ProductStore, ImageStore]:
        if products is None or images is None:
            raise ServiceUnavailableError("The catalog isn't open yet.")
        return products, images

    @router.get("/products")
    def list_products(
        department: Department | None = None,
        category: Category | None = None,
        q: str = "",
    ) -> list[Product]:
        found = stores()[0].all()
        needle = q.strip().lower()[:100]
        return [
            p for p in found
            # unisex pieces belong in both the men's and women's sections
            if (department is None or p.department in (department, "unisex"))
            and (category is None or p.category == category)
            and (not needle or needle in " ".join([p.name, p.category, p.collection, *p.colors]).lower())
        ]

    @router.get("/products/images/{name}")
    def product_image(name: str) -> FileResponse:
        file = stores()[1].path(name)
        if file is None:
            raise NotFoundError("No such image.")
        headers = {"Cache-Control": "public, max-age=31536000, immutable", "X-Content-Type-Options": "nosniff"}
        return FileResponse(file, media_type="image/webp", headers=headers)

    # The upload form is read by hand so the password is checked BEFORE any file is accepted
    @router.post("/admin/products", status_code=201, dependencies=[Depends(require_admin)])
    async def create_product(request: Request) -> Product:
        store, photos = stores()
        length = request.headers.get("content-length", "")
        if not length.isdigit() or int(length) > MAX_REQUEST:
            raise InvalidInputError("That upload is too large.")
        async with request.form(max_files=MAX_IMAGES, max_fields=90) as form:
            try:
                data = ProductInput(
                    name=form.get("name", ""),
                    department=form.get("department", ""),
                    category=form.get("category", ""),
                    price=form.get("price", ""),
                    sizes=form.getlist("sizes"),
                    colors=form.getlist("colors"),
                    collection=form.get("collection", ""),
                    stock=form.get("stock") or 0,
                )
            except ValidationError as exc:
                field = str(exc.errors()[0]["loc"][0])
                raise InvalidInputError(f"Check the {field} field.") from exc
            uploads = [f for f in form.getlist("images") if isinstance(f, UploadFile)]
            if not uploads:
                raise InvalidInputError("Add at least one photo.")
            raw = [await f.read(MAX_BYTES + 1) for f in uploads]
            # one "image_colors" entry per photo, in the same order
            picked = [str(c) for c in form.getlist("image_colors")]
            if picked and len(picked) != len(uploads):
                raise InvalidInputError("Check the photo colors.")
            image_colors = [match_color(c, data.colors) for c in picked]

        # Check every photo before saving any, so a bad one leaves nothing behind
        clean = [await run_in_threadpool(process_image, item) for item in raw]
        names = [photos.save(item) for item in clean]
        try:
            if data.collection:  # reuse the existing spelling, or start the collection
                name = await run_in_threadpool(store.add_collection, data.collection)
                data = data.model_copy(update={"collection": name})
        except Exception:
            for name in names:
                photos.delete(name)
            raise
        product = new_product(data, names, image_colors)
        try:
            await run_in_threadpool(store.add, product)
        except Exception:
            for name in names:
                photos.delete(name)
            raise
        logger.info("product added: %s", product.id)
        return product

    @router.patch("/admin/products/{product_id}", dependencies=[Depends(require_admin)])
    def edit_product(product_id: str, changes: ProductUpdate) -> Product:
        store = stores()[0]
        product = next((p for p in store.all() if p.id == product_id), None)
        if product is None:
            raise NotFoundError("That product is already gone.")
        saved = updated_product(product, changes)
        store.replace(saved)
        logger.info("product updated: %s", product_id)
        return saved

    def find(store: ProductStore, product_id: str) -> Product:
        product = next((p for p in store.all() if p.id == product_id), None)
        if product is None:
            raise NotFoundError("That product is already gone.")
        return product

    def with_photos(store: ProductStore, product: Product, photos: list[tuple[str, str]]) -> Product:
        saved = product.model_copy(update={"images": [n for n, _ in photos], "image_colors": [c for _, c in photos]})
        store.replace(saved)
        return saved

    # Photos of a product that is already saved
    @router.post("/admin/products/{product_id}/images", status_code=201, dependencies=[Depends(require_admin)])
    async def add_photos(product_id: str, request: Request) -> Product:
        store, files = stores()
        length = request.headers.get("content-length", "")
        if not length.isdigit() or int(length) > MAX_REQUEST:
            raise InvalidInputError("That upload is too large.")
        async with request.form(max_files=MAX_IMAGES, max_fields=5) as form:
            uploads = [f for f in form.getlist("images") if isinstance(f, UploadFile)]
            color = str(form.get("color", ""))
            raw = [await f.read(MAX_BYTES + 1) for f in uploads]
        if not raw:
            raise InvalidInputError("Add at least one photo.")
        product = await run_in_threadpool(find, store, product_id)
        color = match_color(color, product.colors)
        if len(product.images) + len(raw) > MAX_IMAGES:
            raise InvalidInputError(f"Up to {MAX_IMAGES} photos per product.")
        clean = [await run_in_threadpool(process_image, item) for item in raw]
        names = [files.save(item) for item in clean]
        try:
            return await run_in_threadpool(
                with_photos, store, product,
                [*zip(product.images, product.image_colors), *((n, color) for n in names)],
            )
        except Exception:
            for name in names:
                files.delete(name)
            raise

    @router.put("/admin/products/{product_id}/images/{name}/main", dependencies=[Depends(require_admin)])
    def make_main_photo(product_id: str, name: str) -> Product:
        """Move a photo to the front, so it is the first one shown for its color."""
        store = stores()[0]
        product = find(store, product_id)
        photos = list(zip(product.images, product.image_colors))
        if name not in product.images:
            raise NotFoundError("No such image.")
        return with_photos(store, product, sorted(photos, key=lambda photo: photo[0] != name))

    @router.delete("/admin/products/{product_id}/images/{name}", dependencies=[Depends(require_admin)])
    def delete_photo(product_id: str, name: str) -> Product:
        store, files = stores()
        product = find(store, product_id)
        if name not in product.images:
            raise NotFoundError("No such image.")
        if len(product.images) == 1:
            raise InvalidInputError("A product needs at least one photo. Add another first.")
        saved = with_photos(store, product, [p for p in zip(product.images, product.image_colors) if p[0] != name])
        files.delete(name)
        return saved

    def existing_collection(store: ProductStore, name: str) -> str:
        found = next((n for n in store.collections() if n.casefold() == name.casefold()), None)
        if found is None:
            raise NotFoundError("That collection doesn't exist.")
        return found

    @router.get("/collections")
    def list_collections() -> list[str]:
        return stores()[0].collections()

    @router.post("/admin/collections", status_code=201, dependencies=[Depends(require_admin)])
    def create_collection(body: CollectionName) -> CollectionName:
        store = stores()[0]
        if any(n.casefold() == body.name.casefold() for n in store.collections()):
            raise InvalidInputError("You already have a collection with that name.")
        store.add_collection(body.name)
        logger.info("collection created")
        return body

    # Names travel in the body or query, not the path, so a "/" in a name can't break the address
    @router.patch("/admin/collections", dependencies=[Depends(require_admin)])
    def rename_collection(body: CollectionRename) -> CollectionName:
        store = stores()[0]
        old = existing_collection(store, body.name)
        taken = any(n.casefold() == body.new_name.casefold() and n != old for n in store.collections())
        if taken:
            raise InvalidInputError("You already have a collection with that name.")
        store.rename_collection(old, body.new_name)
        logger.info("collection renamed")
        return CollectionName(name=body.new_name)

    @router.delete("/admin/collections", status_code=204, dependencies=[Depends(require_admin)])
    def delete_collection(name: str) -> None:
        store = stores()[0]
        store.delete_collection(existing_collection(store, name))
        logger.info("collection deleted")

    @router.put("/admin/products/{product_id}/collection", dependencies=[Depends(require_admin)])
    def set_collection(product_id: str, body: CollectionChoice) -> Product:
        store = stores()[0]
        product = next((p for p in store.all() if p.id == product_id), None)
        if product is None:
            raise NotFoundError("That product is already gone.")
        name = existing_collection(store, body.collection) if body.collection else ""
        saved = product.model_copy(update={"collection": name})
        store.replace(saved)
        return saved

    @router.delete("/admin/products/{product_id}", status_code=204, dependencies=[Depends(require_admin)])
    def delete_product(product_id: str) -> None:
        store, photos = stores()
        product = store.delete(product_id)
        if product is None:
            raise NotFoundError("That product is already gone.")
        for name in product.images:
            photos.delete(name)
        logger.info("product deleted: %s", product_id)

    return router
ASTROVA_EOF

cat > backend/app/checkout.py <<'ASTROVA_EOF'
"""Turn a shopping bag into a payment. The browser says WHAT; the server decides HOW MUCH."""
import logging

from fastapi import APIRouter
from pydantic import BaseModel, ConfigDict, Field

from app.errors import InvalidInputError, ServiceUnavailableError
from app.payments import OrderLine, PaymentGateway
from app.products import ProductStore

logger = logging.getLogger("astrova")


class BagItem(BaseModel):
    # "forbid": a request that tries to send its own price is rejected outright
    model_config = ConfigDict(extra="forbid")

    product_id: str = Field(max_length=64)
    size: str = Field(max_length=30)
    color: str = Field(max_length=30)
    quantity: int = Field(ge=1, le=10)


class CheckoutRequest(BaseModel):
    items: list[BagItem] = Field(min_length=1, max_length=20)


def checkout_router(
    products: ProductStore | None, gateway: PaymentGateway | None, site_url: str
) -> APIRouter:
    router = APIRouter()

    @router.post("/checkout")
    def checkout(body: CheckoutRequest) -> dict[str, str]:
        if products is None or gateway is None:
            raise ServiceUnavailableError("Payments aren't connected yet.")
        catalog = {p.id: p for p in products.all()}
        lines: list[OrderLine] = []
        for item in body.items:
            product = catalog.get(item.product_id)
            if product is None or item.size not in product.sizes or item.color not in product.colors:
                raise InvalidInputError("Something in your bag is no longer available. Remove it and try again.")
            # Count every line for the same size and color together, so stock can't be exceeded by splitting
            wanted = sum(
                i.quantity for i in body.items
                if (i.product_id, i.size, i.color) == (item.product_id, item.size, item.color)
            )
            if wanted > product.stock_of(item.size, item.color):
                raise InvalidInputError(f"{product.name} ({item.size} / {item.color}) is sold out or low on stock.")
            lines.append(OrderLine(product.name, f"{item.size} / {item.color}", product.price_cents, item.quantity))
        url = gateway.create_checkout(
            lines,
            # Stripe fills in the {CHECKOUT_SESSION_ID} placeholder itself
            success_url=f"{site_url}/checkout/success?session_id={{CHECKOUT_SESSION_ID}}",
            cancel_url=f"{site_url}/cart",
        )
        logger.info("checkout started with %d line(s)", len(lines))
        return {"url": url}

    return router
ASTROVA_EOF

cat > backend/app/config.py <<'ASTROVA_EOF'
"""Configuration: the only module that reads environment variables."""
import os
from dataclasses import dataclass, field


@dataclass(frozen=True)  # frozen: settings can't be changed by accident at runtime
class Settings:
    environment: str
    allowed_origins: tuple[str, ...]
    log_level: str
    subscribers_db: str = ""  # empty = signups are switched off
    admin_password: str = field(default="", repr=False)
    catalog_db: str = ""  # empty = the catalog is switched off
    uploads_dir: str = ""
    stripe_secret_key: str = field(default="", repr=False)  # empty = checkout is off
    site_url: str = "http://localhost:5173"  # where Stripe sends shoppers back to
    admin_open: bool = False  # True = any password is accepted (local development only)


def load_settings() -> Settings:
    """Build settings from the environment, with safe local defaults."""
    origins = os.getenv("ASTROVA_ALLOWED_ORIGINS", "http://localhost:5173")
    environment = os.getenv("ASTROVA_ENV", "dev")
    # A file on disk is only safe for local work: Lambda's disk is temporary
    stripe_key = os.getenv("STRIPE_SECRET_KEY", "")
    # Local work must never be able to charge a real card
    if environment == "dev" and stripe_key and not stripe_key.startswith(("sk_test_", "rk_test_")):
        raise ValueError("Use a Stripe TEST key (sk_test_...) in development.")
    password = os.getenv("ASTROVA_ADMIN_PASSWORD", "")
    default_db = "subscribers.db" if environment == "dev" else ""
    return Settings(
        environment=environment,
        # Comma-separated list -> tuple, ignoring blanks
        allowed_origins=tuple(o.strip() for o in origins.split(",") if o.strip()),
        log_level=os.getenv("ASTROVA_LOG_LEVEL", "INFO").upper(),
        subscribers_db=os.getenv("ASTROVA_SUBSCRIBERS_DB", default_db),
        admin_password=password,
        # Temporary: on your own computer, with no password chosen, any password signs in.
        # Never on AWS, even if ASTROVA_ENV is forgotten there.
        admin_open=environment == "dev" and not password and "AWS_LAMBDA_FUNCTION_NAME" not in os.environ,
        catalog_db=os.getenv("ASTROVA_CATALOG_DB", "catalog.db" if environment == "dev" else ""),
        uploads_dir=os.getenv("ASTROVA_UPLOADS_DIR", "uploads" if environment == "dev" else ""),
        stripe_secret_key=stripe_key,
        site_url=os.getenv("ASTROVA_SITE_URL", "http://localhost:5173").rstrip("/"),
    )
ASTROVA_EOF

cat > backend/app/errors.py <<'ASTROVA_EOF'
"""Custom errors, so every failure leaves the API in the same JSON shape."""


class AstrovaError(Exception):
    """Base class for errors we raise on purpose."""

    status_code: int = 400
    code: str = "bad_request"

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


class NotFoundError(AstrovaError):
    status_code = 404
    code = "not_found"


class UnauthorizedError(AstrovaError):
    status_code = 401
    code = "unauthorized"


class InvalidInputError(AstrovaError):
    status_code = 422
    code = "invalid_request"


class ServiceUnavailableError(AstrovaError):
    status_code = 503
    code = "unavailable"
ASTROVA_EOF

cat > backend/app/images.py <<'ASTROVA_EOF'
"""Uploaded product photos.

A file is never trusted because of its name or type header. Pillow has to decode
it, and we save a fresh copy, which also strips hidden data such as GPS location.
"""
import re
import uuid
from io import BytesIO
from pathlib import Path
from typing import Protocol

from PIL import Image, ImageOps, UnidentifiedImageError

from app.errors import InvalidInputError

MAX_IMAGES = 24  # per product, across all its colors
MAX_BYTES = 5 * 1024 * 1024
MAX_PIXELS = 40_000_000  # a tiny file can unpack into a huge image
_NAME = re.compile(r"[0-9a-f]{32}\.webp")


def process_image(raw: bytes) -> bytes:
    """Check an upload and return it as a clean WebP, at most 1600px on a side."""
    if len(raw) > MAX_BYTES:
        raise InvalidInputError("Each photo must be 5 MB or smaller.")
    try:
        with Image.open(BytesIO(raw)) as source:
            if source.format not in {"JPEG", "PNG", "WEBP"}:
                raise InvalidInputError("Photos must be JPG, PNG or WebP.")
            if source.width * source.height > MAX_PIXELS:
                raise InvalidInputError("That photo's dimensions are too large.")
            image = ImageOps.exif_transpose(source)  # keep phone photos upright
            image = image.convert("RGBA" if image.has_transparency_data else "RGB")
    except (UnidentifiedImageError, OSError) as exc:
        raise InvalidInputError("One of those files isn't a readable photo.") from exc
    image.thumbnail((1600, 1600))
    out = BytesIO()
    image.save(out, "WEBP", quality=85)
    return out.getvalue()


class ImageStore(Protocol):
    """S3 will implement these three methods when we move to AWS."""

    def save(self, data: bytes) -> str: ...

    def path(self, name: str) -> Path | None: ...

    def delete(self, name: str) -> None: ...


class LocalImageStore:
    def __init__(self, folder: Path) -> None:
        self._folder = folder

    def save(self, data: bytes) -> str:
        self._folder.mkdir(parents=True, exist_ok=True)
        name = f"{uuid.uuid4().hex}.webp"  # our name, never the uploader's
        (self._folder / name).write_bytes(data)
        return name

    def path(self, name: str) -> Path | None:
        # Only names we could have generated, so "../" tricks can't reach other files
        if not _NAME.fullmatch(name):
            return None
        file = self._folder / name
        return file if file.is_file() else None

    def delete(self, name: str) -> None:
        file = self.path(name)
        if file:
            file.unlink(missing_ok=True)
ASTROVA_EOF

cat > backend/app/main.py <<'ASTROVA_EOF'
"""API entry point. `app` runs locally with uvicorn; `handler` runs on AWS Lambda."""
import logging
from datetime import datetime, timezone
from pathlib import Path

from fastapi import Depends, FastAPI, Request, Response
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from mangum import Mangum

from app.catalog import catalog_router
from app.checkout import checkout_router
from app.config import Settings, load_settings
from app.errors import AstrovaError, ServiceUnavailableError
from app.images import ImageStore, LocalImageStore
from app.metrics import Metrics, build_metrics
from app.payments import PaymentGateway, StripeGateway
from app.products import ProductStore, SqliteProductStore
from app.schemas import SubscribeRequest
from app.security import admin_guard
from app.subscribers import SqliteSubscriberStore, SubscriberStore

logger = logging.getLogger("astrova")


def create_app(
    settings: Settings | None = None,
    store: SubscriberStore | None = None,
    products: ProductStore | None = None,
    images: ImageStore | None = None,
    gateway: PaymentGateway | None = None,
) -> FastAPI:
    """App factory: tests can pass their own settings and stores."""
    settings = settings or load_settings()
    logger.setLevel(settings.log_level)
    if store is None and settings.subscribers_db:
        store = SqliteSubscriberStore(Path(settings.subscribers_db))

    if products is None and settings.catalog_db:
        products = SqliteProductStore(Path(settings.catalog_db))
    if images is None and settings.uploads_dir:
        images = LocalImageStore(Path(settings.uploads_dir))

    if gateway is None and settings.stripe_secret_key:
        gateway = StripeGateway(settings.stripe_secret_key)

    # Interactive docs are handy in dev and unnecessary surface area in prod
    is_prod = settings.environment == "prod"
    app = FastAPI(
        title="ASTROVA API",
        docs_url=None if is_prod else "/docs",
        redoc_url=None,
        openapi_url=None if is_prod else "/openapi.json",
    )

    # CORS: only our own storefront may call this API from a browser
    app.add_middleware(
        CORSMiddleware,
        allow_origins=list(settings.allowed_origins),
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE"],
        allow_headers=["Content-Type", "Authorization"],
    )

    @app.exception_handler(AstrovaError)
    async def handle_astrova_error(request: Request, exc: AstrovaError) -> JSONResponse:
        logger.warning("%s on %s: %s", exc.code, request.url.path, exc.message)
        return JSONResponse(
            status_code=exc.status_code,
            content={"error": {"code": exc.code, "message": exc.message}},
        )

    @app.exception_handler(RequestValidationError)
    async def handle_invalid_request(request: Request, exc: RequestValidationError) -> JSONResponse:
        # Same shape as our own errors, without echoing the input back
        return JSONResponse(
            status_code=422,
            content={"error": {"code": "invalid_request", "message": "Check what you entered."}},
        )

    @app.post("/subscribe")
    def subscribe(body: SubscribeRequest) -> dict[str, str]:
        reply = {"message": "You're on the list."}
        if body.website:  # a bot: answer normally, save nothing
            return reply
        if store is None:
            raise ServiceUnavailableError("Signups aren't open yet.")
        if store.add(body.email.lower()):
            logger.info("new subscriber")  # never log the address itself
        # Same answer for a repeat signup, so nobody can test who is on the list
        return reply

    @app.get("/admin/metrics", dependencies=[Depends(admin_guard(settings))])
    def admin_metrics(response: Response) -> Metrics:
        if store is None:
            raise ServiceUnavailableError("There is no signup database yet.")
        response.headers["Cache-Control"] = "no-store"  # private numbers: don't cache
        return build_metrics(store.counts_by_day(), datetime.now(timezone.utc).date())

    app.include_router(catalog_router(products, images, admin_guard(settings)))

    app.include_router(checkout_router(products, gateway, settings.site_url))

    @app.get("/health")
    def health() -> dict[str, str]:
        return {"status": "ok", "environment": settings.environment}

    return app


app = create_app()
handler = Mangum(app)  # Translates API Gateway events into requests FastAPI understands
ASTROVA_EOF

cat > backend/app/metrics.py <<'ASTROVA_EOF'
"""Turns raw signup counts into the numbers the admin page shows."""
from datetime import date, timedelta
from typing import TypedDict


class DayCount(TypedDict):
    date: str
    count: int


class Metrics(TypedDict):
    total: int
    last_7_days: int
    daily: list[DayCount]


def build_metrics(by_day: dict[str, int], today: date, days: int = 14) -> Metrics:
    """`by_day` maps "YYYY-MM-DD" to signups. Days with none are filled in as 0."""
    window = [(today - timedelta(days=n)).isoformat() for n in range(days - 1, -1, -1)]
    daily: list[DayCount] = [{"date": d, "count": by_day.get(d, 0)} for d in window]
    return {
        "total": sum(by_day.values()),
        "last_7_days": sum(day["count"] for day in daily[-7:]),
        "daily": daily,
    }
ASTROVA_EOF

cat > backend/app/payments.py <<'ASTROVA_EOF'
"""Payments go through Stripe's hosted page: card numbers never touch our servers."""
from dataclasses import dataclass
from typing import Protocol

import stripe

from app.errors import ServiceUnavailableError


@dataclass(frozen=True)
class OrderLine:
    """One priced line. Built from OUR catalog, never from what the browser says."""

    name: str
    details: str
    unit_amount_cents: int
    quantity: int


class PaymentGateway(Protocol):
    def create_checkout(self, lines: list[OrderLine], success_url: str, cancel_url: str) -> str:
        """Start a payment and return the address to send the shopper to."""
        ...


class StripeGateway:
    def __init__(self, secret_key: str) -> None:
        self._client = stripe.StripeClient(secret_key)

    def create_checkout(self, lines: list[OrderLine], success_url: str, cancel_url: str) -> str:
        try:
            session = self._client.v1.checkout.sessions.create(params={
                "mode": "payment",
                "line_items": [
                    {
                        "quantity": line.quantity,
                        "price_data": {
                            "currency": "usd",
                            "unit_amount": line.unit_amount_cents,
                            "product_data": {"name": line.name, "description": line.details},
                        },
                    }
                    for line in lines
                ],
                "shipping_address_collection": {"allowed_countries": ["US"]},
                "success_url": success_url,
                "cancel_url": cancel_url,
            })
        except stripe.StripeError as exc:
            # Stripe's own message can contain account details, so it isn't passed to shoppers
            raise ServiceUnavailableError("Checkout isn't available right now.") from exc
        if not session.url:
            raise ServiceUnavailableError("Checkout isn't available right now.")
        return session.url
ASTROVA_EOF

cat > backend/app/products.py <<'ASTROVA_EOF'
"""The product catalog: what a product is, and where the list is kept."""
import json
import sqlite3
import uuid
from contextlib import closing
from datetime import datetime, timezone
from decimal import Decimal
from pathlib import Path
from typing import Literal, Protocol

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.errors import InvalidInputError

Department = Literal["men", "women", "unisex"]
Category = Literal["t-shirts", "hoodies-jackets", "pants", "shorts"]


MAX_STOCK = 100_000


class Variant(BaseModel):
    """How many of one size and color are on the shelf."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    size: str
    color: str
    quantity: int = Field(ge=0, le=MAX_STOCK)


class ProductDetails(BaseModel):
    """What the admin types in. Anything outside these limits is rejected."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    name: str = Field(min_length=1, max_length=120)
    # Decimal, never float: money must not pick up rounding errors
    price: Decimal = Field(gt=0, le=100_000, decimal_places=2)
    sizes: list[str] = Field(min_length=1, max_length=20)
    colors: list[str] = Field(min_length=1, max_length=20)

    @field_validator("sizes", "colors")
    @classmethod
    def tidy(cls, values: list[str]) -> list[str]:
        """Drop blanks and repeats, keeping the order they were typed in."""
        cleaned = list(dict.fromkeys(v.strip() for v in values if v.strip()))
        if not cleaned or any(len(v) > 30 for v in cleaned):
            raise ValueError("Each entry needs 1 to 30 characters.")
        return cleaned


class ProductInput(ProductDetails):
    """A brand new product."""

    department: Department
    category: Category
    collection: str = Field(default="", max_length=80)
    stock: int = Field(default=0, ge=0, le=MAX_STOCK)  # starting count for every size and color


class ProductUpdate(ProductDetails):
    """What can be edited later. Anything left out of `inventory` counts as zero."""

    inventory: list[Variant] = Field(max_length=400)


class CollectionName(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    name: str = Field(min_length=1, max_length=80)


class CollectionRename(CollectionName):
    new_name: str = Field(min_length=1, max_length=80)


class CollectionChoice(BaseModel):
    """Which collection a product is in. Empty takes it out of its collection."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    collection: str = Field(max_length=80)


class Product(BaseModel):
    id: str
    name: str
    department: Department
    category: Category
    price_cents: int
    sizes: list[str]
    colors: list[str]
    collection: str
    images: list[str]  # file names; the API serves them at /products/images/{name}
    image_colors: list[str] = []  # same order as images; "" is a photo for any color

    @model_validator(mode="after")
    def one_color_per_image(self) -> "Product":
        # Products saved before photos had colors get "" for each one
        self.image_colors = (self.image_colors + [""] * len(self.images))[: len(self.images)]
        return self
    created_at: str
    inventory: list[Variant] = []

    def stock_of(self, size: str, color: str) -> int:
        return next((v.quantity for v in self.inventory if v.size == size and v.color == color), 0)


def stock_grid(sizes: list[str], colors: list[str], counts: dict[tuple[str, str], int]) -> list[Variant]:
    """Exactly one entry for every size and color the product comes in."""
    return [Variant(size=s, color=c, quantity=counts.get((s, c), 0)) for s in sizes for c in colors]


def match_color(color: str, colors: list[str]) -> str:
    """The product's own spelling of a color, "" for any color, or an error."""
    if not color.strip():
        return ""
    found = next((c for c in colors if c.casefold() == color.strip().casefold()), None)
    if found is None:
        raise InvalidInputError(f"{color.strip()[:40]} isn't one of this product's colors.")
    return found


def updated_product(product: Product, data: ProductUpdate) -> Product:
    counts = {(v.size, v.color): v.quantity for v in data.inventory}
    return product.model_copy(update={
        # a removed color's photos are kept, as photos for any color
        "image_colors": [c if c in data.colors else "" for c in product.image_colors],
        "name": data.name,
        "price_cents": int(data.price * 100),
        "sizes": data.sizes,
        "colors": data.colors,
        "inventory": stock_grid(data.sizes, data.colors, counts),
    })


def new_product(data: ProductInput, images: list[str], image_colors: list[str] | None = None) -> Product:
    return Product(
        id=uuid.uuid4().hex,
        price_cents=int(data.price * 100),
        images=images,
        image_colors=image_colors or [],
        created_at=datetime.now(timezone.utc).isoformat(),
        inventory=stock_grid(data.sizes, data.colors, {(s, c): data.stock for s in data.sizes for c in data.colors}),
        **data.model_dump(exclude={"price", "stock"}),
    )


class ProductStore(Protocol):
    def add(self, product: Product) -> None: ...

    def all(self) -> list[Product]:
        """Newest first."""
        ...

    def replace(self, product: Product) -> None:
        """Save changes to an existing product."""
        ...

    def delete(self, product_id: str) -> Product | None:
        """Remove a product and return it, or None if it wasn't there."""
        ...

    def collections(self) -> list[str]:
        """Every collection name, A to Z, including ones with no products yet."""
        ...

    def add_collection(self, name: str) -> str:
        """Create it if new. Returns the stored spelling, so "orbit" can't duplicate "Orbit"."""
        ...

    def rename_collection(self, old: str, new: str) -> None:
        """Rename it and move its products along."""
        ...

    def delete_collection(self, name: str) -> None:
        """Remove the collection. Its products stay in the catalog."""
        ...


class SqliteProductStore:
    """Local development store. DynamoDB will implement the same four methods."""

    def __init__(self, path: Path) -> None:
        self._path = path

    def add(self, product: Product) -> None:
        with closing(self._connect()) as db, db:
            db.execute(
                "INSERT INTO products (id, created_at, data) VALUES (?, ?, ?)",
                (product.id, product.created_at, product.model_dump_json()),
            )

    def all(self) -> list[Product]:
        with closing(self._connect()) as db:
            rows = db.execute("SELECT data FROM products ORDER BY created_at DESC").fetchall()
        return [Product(**json.loads(row[0])) for row in rows]

    def replace(self, product: Product) -> None:
        with closing(self._connect()) as db, db:
            db.execute("UPDATE products SET data = ? WHERE id = ?", (product.model_dump_json(), product.id))

    def delete(self, product_id: str) -> Product | None:
        with closing(self._connect()) as db, db:
            row = db.execute("SELECT data FROM products WHERE id = ?", (product_id,)).fetchone()
            if row is None:
                return None
            db.execute("DELETE FROM products WHERE id = ?", (product_id,))
        return Product(**json.loads(row[0]))

    def collections(self) -> list[str]:
        with closing(self._connect()) as db:
            rows = db.execute("SELECT name FROM collections").fetchall()
        names = {row[0].casefold(): row[0] for row in rows}
        for product in self.all():  # catalogs made before collections had their own table
            if product.collection:
                names.setdefault(product.collection.casefold(), product.collection)
        return sorted(names.values(), key=str.casefold)

    def add_collection(self, name: str) -> str:
        existing = next((n for n in self.collections() if n.casefold() == name.casefold()), None)
        if existing is not None:
            return existing
        with closing(self._connect()) as db, db:
            db.execute("INSERT OR IGNORE INTO collections (name) VALUES (?)", (name,))
        return name

    def rename_collection(self, old: str, new: str) -> None:
        moved = [p for p in self.all() if p.collection.casefold() == old.casefold()]
        with closing(self._connect()) as db, db:  # one transaction: all of it or none
            db.execute("DELETE FROM collections WHERE name = ?", (old,))
            db.execute("INSERT OR IGNORE INTO collections (name) VALUES (?)", (new,))
            for product in moved:
                changed = product.model_copy(update={"collection": new})
                db.execute("UPDATE products SET data = ? WHERE id = ?", (changed.model_dump_json(), product.id))

    def delete_collection(self, name: str) -> None:
        members = [p for p in self.all() if p.collection.casefold() == name.casefold()]
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM collections WHERE name = ?", (name,))
            for product in members:
                changed = product.model_copy(update={"collection": ""})
                db.execute("UPDATE products SET data = ? WHERE id = ?", (changed.model_dump_json(), product.id))

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS products ("
            "id TEXT PRIMARY KEY, created_at TEXT NOT NULL, data TEXT NOT NULL)"
        )
        db.execute("CREATE TABLE IF NOT EXISTS collections (name TEXT PRIMARY KEY)")
        return db
ASTROVA_EOF

cat > backend/app/schemas.py <<'ASTROVA_EOF'
"""Shapes of the data coming in. Pydantic rejects anything that doesn't fit."""
from pydantic import BaseModel, EmailStr, Field


class SubscribeRequest(BaseModel):
    email: EmailStr
    # Honeypot: hidden on the page, so people leave it empty and simple bots fill it in
    website: str = Field(default="", max_length=200)
ASTROVA_EOF

cat > backend/app/security.py <<'ASTROVA_EOF'
"""Who is allowed into admin routes.

This is a placeholder password screen. Real accounts, with hashed passwords and a
limit on guesses, have to replace it before the store goes online.
"""
import hmac
from collections.abc import Callable
from urllib.parse import unquote

from fastapi import Header

from app.config import Settings
from app.errors import ServiceUnavailableError, UnauthorizedError

MIN_ONLINE_PASSWORD = 32  # outside local development, short passwords count as not set up


def admin_guard(settings: Settings) -> Callable[..., None]:
    """Build a FastAPI dependency that checks the password sent with each request."""

    def require_admin(authorization: str = Header(default="")) -> None:
        scheme, _, sent = authorization.partition(" ")
        given = unquote(sent)  # the page encodes it so any character can be typed
        expected = settings.admin_password
        if settings.admin_open:
            if scheme != "Bearer" or not given:
                raise UnauthorizedError("Sign in required.")
            return
        # Fail closed: nothing configured means nobody gets in
        if not expected or (settings.environment != "dev" and len(expected) < MIN_ONLINE_PASSWORD):
            raise ServiceUnavailableError("Admin isn't set up.")
        # compare_digest takes the same time however wrong the guess is
        if scheme != "Bearer" or not hmac.compare_digest(given.encode(), expected.encode()):
            raise UnauthorizedError("Sign in required.")

    return require_admin
ASTROVA_EOF

cat > backend/app/subscribers.py <<'ASTROVA_EOF'
"""Where newsletter signups are kept.

The route only knows the `SubscriberStore` shape, so moving from SQLite (local)
to DynamoDB (AWS) later means writing one new class, not changing the route.
"""
import sqlite3
from contextlib import closing
from pathlib import Path
from typing import Protocol


class SubscriberStore(Protocol):
    def add(self, email: str) -> bool:
        """Save an email. Returns False if it was already on the list."""
        ...

    def counts_by_day(self) -> dict[str, int]:
        """Signups per UTC day, as {"YYYY-MM-DD": count}. No addresses."""
        ...


class SqliteSubscriberStore:
    """Local development store: one file, nothing to install."""

    def __init__(self, path: Path) -> None:
        self._path = path

    def add(self, email: str) -> bool:
        # closing() closes the connection; `with db` commits the transaction
        with closing(self._connect()) as db, db:
            # The ? placeholder keeps user input out of the SQL itself (no injection)
            cursor = db.execute("INSERT OR IGNORE INTO subscribers (email) VALUES (?)", (email,))
            return cursor.rowcount == 1

    def counts_by_day(self) -> dict[str, int]:
        with closing(self._connect()) as db:
            rows = db.execute("SELECT date(created_at), COUNT(*) FROM subscribers GROUP BY 1")
            return dict(rows.fetchall())

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS subscribers ("
            "email TEXT PRIMARY KEY, "
            "created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)"
        )
        return db
ASTROVA_EOF

cat > backend/requirements.txt <<'ASTROVA_EOF'
fastapi==0.168.5
mangum==0.22.0
email-validator==2.4.0
python-multipart==0.0.37
pillow==13.0.0
stripe==17.2.0
ASTROVA_EOF

cat > backend/tests/test_admin.py <<'ASTROVA_EOF'
from datetime import date
from pathlib import Path
from urllib.parse import quote

import pytest
from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.main import create_app
from app.metrics import build_metrics

TOKEN = "t" * 40


def make_client(tmp_path: Path, token: str = TOKEN) -> TestClient:
    return TestClient(create_app(Settings("dev", (), "INFO", str(tmp_path / "s.db"), token)))


def auth(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def test_metrics_need_the_right_token(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.get("/admin/metrics").status_code == 401
    assert client.get("/admin/metrics", headers=auth("wrong")).status_code == 401


def test_online_admin_is_closed_without_a_long_password(tmp_path: Path) -> None:
    for password in ("", "short"):
        settings = Settings("prod", (), "INFO", str(tmp_path / "s.db"), password)
        response = TestClient(create_app(settings)).get("/admin/metrics", headers=auth(password or "x"))
        assert response.status_code == 503


def test_any_password_works_locally_when_none_is_chosen(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.delenv("ASTROVA_ADMIN_PASSWORD", raising=False)
    monkeypatch.delenv("ASTROVA_ENV", raising=False)
    monkeypatch.setenv("ASTROVA_SUBSCRIBERS_DB", str(tmp_path / "s.db"))
    client = TestClient(create_app(load_settings()))
    assert client.get("/admin/metrics", headers=auth("anything")).status_code == 200
    assert client.get("/admin/metrics").status_code == 401  # still needs something typed


def test_the_open_door_never_opens_online(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.delenv("ASTROVA_ADMIN_PASSWORD", raising=False)
    monkeypatch.setenv("ASTROVA_ENV", "prod")
    assert not load_settings().admin_open
    monkeypatch.delenv("ASTROVA_ENV")
    monkeypatch.setenv("AWS_LAMBDA_FUNCTION_NAME", "astrova-api")
    assert not load_settings().admin_open


def test_a_chosen_password_is_enforced_even_with_symbols(tmp_path: Path) -> None:
    client = make_client(tmp_path, "my pass ✨")
    assert client.get("/admin/metrics", headers=auth(quote("my pass ✨"))).status_code == 200
    assert client.get("/admin/metrics", headers=auth("guess")).status_code == 401


def test_metrics_count_signups_without_exposing_addresses(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    for email in ("a@example.com", "b@example.com"):
        client.post("/subscribe", json={"email": email})
    response = client.get("/admin/metrics", headers=auth(TOKEN))
    assert response.status_code == 200
    assert response.json()["total"] == 2
    assert response.headers["cache-control"] == "no-store"
    assert "example.com" not in response.text


def test_empty_days_are_zero_and_the_week_is_seven_days() -> None:
    metrics = build_metrics({"2026-12-26": 3, "2026-12-20": 1, "2026-12-19": 5}, date(2026, 12, 26))
    assert len(metrics["daily"]) == 14
    assert metrics["last_7_days"] == 4  # Dec 20 to 26; Dec 19 is outside
    assert metrics["total"] == 9


def test_password_is_not_printed_with_settings() -> None:
    assert TOKEN not in repr(Settings("dev", (), "INFO", "", TOKEN))
ASTROVA_EOF

cat > backend/tests/test_catalog.py <<'ASTROVA_EOF'
from io import BytesIO
from pathlib import Path
from typing import Any

from fastapi.testclient import TestClient
from PIL import Image

from app.config import Settings
from app.main import create_app

TOKEN = "t" * 40
AUTH = {"Authorization": f"Bearer {TOKEN}"}


def make_client(tmp_path: Path) -> TestClient:
    settings = Settings("dev", (), "INFO", "", TOKEN, str(tmp_path / "c.db"), str(tmp_path / "up"))
    return TestClient(create_app(settings))


def photo(fmt: str = "PNG") -> bytes:
    out = BytesIO()
    Image.new("RGB", (2000, 1000), "black").save(out, fmt)
    return out.getvalue()


def add(client: TestClient, files: list[bytes] | None = None, headers: dict[str, str] = AUTH, **changes: Any):
    data: dict[str, Any] = {
        "name": "Cosmic Soul Tee", "department": "unisex", "category": "t-shirts",
        "price": "48.50", "sizes": ["S", "M", "M"], "colors": ["Washed black"], "collection": "Orbit",
    }
    data.update(changes)
    uploads = [("images", (f"{i}.png", raw, "image/png")) for i, raw in enumerate(files if files is not None else [photo()])]
    return client.post("/admin/products", data=data, files=uploads, headers=headers)


def saved_files(tmp_path: Path) -> list[Path]:
    return list((tmp_path / "up").glob("*"))


def test_admin_adds_a_product_and_shoppers_see_it(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    created = add(client)
    assert created.status_code == 201
    assert created.json()["price_cents"] == 4850
    assert created.json()["sizes"] == ["S", "M"]
    listed = client.get("/products").json()
    assert [p["name"] for p in listed] == ["Cosmic Soul Tee"]
    image = client.get(f"/products/images/{listed[0]['images'][0]}")
    assert image.headers["content-type"] == "image/webp"
    assert Image.open(BytesIO(image.content)).size == (1600, 800)


def test_filters_and_search(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    add(client)  # unisex tee
    add(client, name="Orbit Pants", department="men", category="pants", collection="")

    def names(query: str) -> set[str]:
        return {p["name"] for p in client.get(f"/products?{query}").json()}

    assert names("department=women") == {"Cosmic Soul Tee"}
    assert names("department=men") == {"Cosmic Soul Tee", "Orbit Pants"}
    assert names("category=pants") == {"Orbit Pants"}
    assert names("q=SOUL") == {"Cosmic Soul Tee"}
    assert names("q=nothing") == set()


def test_only_the_admin_can_add_or_delete(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert add(client, headers={}).status_code == 401
    assert client.delete("/admin/products/abc").status_code == 401
    assert saved_files(tmp_path) == []


def test_bad_input_and_fake_photos_are_rejected(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    for changes in ({"price": "-1"}, {"price": "1.999"}, {"category": "socks"}, {"sizes": [""]}, {"name": " "}):
        assert add(client, **changes).status_code == 422, changes
    assert add(client, files=[]).status_code == 422
    assert add(client, files=[photo(), b"<script>alert(1)</script>"]).status_code == 422
    assert add(client, files=[photo("GIF")]).status_code == 422
    assert add(client, files=[b"0" * (5 * 1024 * 1024 + 1)]).status_code == 422
    assert saved_files(tmp_path) == []  # nothing half-saved
    assert client.get("/products").json() == []


def test_deleting_a_product_removes_its_photos(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product_id = add(client).json()["id"]
    assert client.delete(f"/admin/products/{product_id}", headers=AUTH).status_code == 204
    assert client.get("/products").json() == []
    assert saved_files(tmp_path) == []
    assert client.delete(f"/admin/products/{product_id}", headers=AUTH).status_code == 404


def test_image_route_only_serves_our_files(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    for name in ("..%2Fc.db", "c.db", "a" * 32 + ".webp"):
        assert client.get(f"/products/images/{name}").status_code == 404


def test_catalog_is_off_without_storage(tmp_path: Path) -> None:
    client = TestClient(create_app(Settings("prod", (), "INFO")))
    assert client.get("/products").status_code == 503


def test_admin_edits_sizes_colors_and_stock(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product = add(client, stock="3").json()
    assert {v["quantity"] for v in product["inventory"]} == {3}
    changes = {
        "name": "Soul Tee", "price": "50", "sizes": ["M", "XL"], "colors": ["Black"],
        "inventory": [{"size": "M", "color": "Black", "quantity": 0}, {"size": "Z", "color": "Black", "quantity": 9}],
    }
    url = f"/admin/products/{product['id']}"
    assert client.patch(url, json=changes).status_code == 401
    assert client.patch(url, json=changes, headers=AUTH).status_code == 200
    saved = client.get("/products").json()[0]
    assert (saved["name"], saved["price_cents"], saved["images"]) == ("Soul Tee", 5000, product["images"])
    # one entry per size and color: the unknown size is dropped, the missing one is zero
    assert saved["inventory"] == [
        {"size": "M", "color": "Black", "quantity": 0},
        {"size": "XL", "color": "Black", "quantity": 0},
    ]
    changes["inventory"] = [{"size": "M", "color": "Black", "quantity": -1}]
    assert client.patch(url, json=changes, headers=AUTH).status_code == 422
    assert client.patch("/admin/products/nope", json={**changes, "inventory": []}, headers=AUTH).status_code == 404


def test_collections_can_be_created_renamed_filled_and_deleted(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.post("/admin/collections", json={"name": "Nebula"}, headers=AUTH).status_code == 201
    assert client.post("/admin/collections", json={"name": "nebula"}, headers=AUTH).status_code == 422
    product_id = add(client, collection="").json()["id"]
    url = f"/admin/products/{product_id}/collection"

    assert client.put(url, json={"collection": "NEBULA"}, headers=AUTH).json()["collection"] == "Nebula"
    renamed = client.patch("/admin/collections", json={"name": "Nebula", "new_name": "Void / 01"}, headers=AUTH)
    assert renamed.status_code == 200
    assert client.get("/collections").json() == ["Void / 01"]
    assert client.get("/products").json()[0]["collection"] == "Void / 01"

    assert client.put(url, json={"collection": ""}, headers=AUTH).json()["collection"] == ""
    assert client.put(url, json={"collection": "Missing"}, headers=AUTH).status_code == 404
    client.put(url, json={"collection": "Void / 01"}, headers=AUTH)
    assert client.delete("/admin/collections", params={"name": "Void / 01"}, headers=AUTH).status_code == 204
    assert client.get("/collections").json() == []
    assert client.get("/products").json()[0]["collection"] == ""  # the product itself stays


def test_adding_a_product_reuses_the_collection_spelling(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    add(client, collection="Orbit")
    assert add(client, collection="orbit").json()["collection"] == "Orbit"
    assert client.get("/collections").json() == ["Orbit"]


def test_collections_are_admin_only_and_renames_cannot_collide(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.post("/admin/collections", json={"name": "A"}).status_code == 401
    assert client.delete("/admin/collections?name=A").status_code == 401
    for name in ("A", "B"):
        client.post("/admin/collections", json={"name": name}, headers=AUTH)
    clash = client.patch("/admin/collections", json={"name": "A", "new_name": "b"}, headers=AUTH)
    assert clash.status_code == 422
    assert client.post("/admin/collections", json={"name": "  "}, headers=AUTH).status_code == 422


def test_photos_can_be_tagged_with_a_color(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    made = add(client, files=[photo(), photo()], colors=["Black", "Cream"], image_colors=["cream", ""])
    assert made.status_code == 201
    assert made.json()["image_colors"] == ["Cream", ""]
    assert add(client, colors=["Black"], image_colors=["Pink"]).status_code == 422
    assert len(saved_files(tmp_path)) == 2  # the rejected one left nothing behind


def test_photos_of_a_saved_product_can_be_added_ordered_and_removed(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product = add(client, colors=["Black", "Cream"]).json()
    url = f"/admin/products/{product['id']}/images"
    upload = [("images", ("c.png", photo(), "image/png"))]

    assert client.post(url, files=upload).status_code == 401
    assert client.post(url, files=upload, data={"color": "Pink"}, headers=AUTH).status_code == 422
    added = client.post(url, files=upload, data={"color": "cream"}, headers=AUTH)
    assert added.status_code == 201
    assert added.json()["image_colors"] == ["", "Cream"]
    first, second = added.json()["images"]

    moved = client.put(f"{url}/{second}/main", headers=AUTH).json()
    assert moved["images"] == [second, first] and moved["image_colors"] == ["Cream", ""]
    assert client.delete(f"{url}/{first}").status_code == 401
    assert client.delete(f"{url}/{first}", headers=AUTH).json()["images"] == [second]
    assert [f.name for f in saved_files(tmp_path)] == [second]
    assert client.delete(f"{url}/{second}", headers=AUTH).status_code == 422  # keeps one


def test_removing_a_color_keeps_its_photos_for_any_color(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    product = add(client, colors=["Black", "Cream"], image_colors=["Cream"]).json()
    changes = {"name": "Tee", "price": "10", "sizes": ["M"], "colors": ["Black"], "inventory": []}
    saved = client.patch(f"/admin/products/{product['id']}", json=changes, headers=AUTH).json()
    assert saved["images"] == product["images"] and saved["image_colors"] == [""]
ASTROVA_EOF

cat > backend/tests/test_checkout.py <<'ASTROVA_EOF'
from pathlib import Path
from typing import Any

import pytest
import stripe
from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.errors import ServiceUnavailableError
from app.main import create_app
from app.payments import OrderLine, StripeGateway
from app.products import ProductInput, SqliteProductStore, new_product


class FakeGateway:
    def __init__(self) -> None:
        self.calls: list[tuple[list[OrderLine], str, str]] = []

    def create_checkout(self, lines: list[OrderLine], success_url: str, cancel_url: str) -> str:
        self.calls.append((lines, success_url, cancel_url))
        return "https://checkout.stripe.com/c/test"


def setup(tmp_path: Path) -> tuple[TestClient, FakeGateway, str]:
    store = SqliteProductStore(tmp_path / "c.db")
    data = ProductInput(name="Tee", department="men", category="t-shirts", price="48.00", sizes=["M"], colors=["Black"], stock=5)
    product = new_product(data, ["x.webp"])
    store.add(product)
    gateway = FakeGateway()
    app = create_app(Settings("dev", (), "INFO"), products=store, gateway=gateway)
    return TestClient(app), gateway, product.id


def item(product_id: str, **changes: Any) -> dict[str, Any]:
    return {"product_id": product_id, "size": "M", "color": "Black", "quantity": 2, **changes}


def test_prices_come_from_the_catalog(tmp_path: Path) -> None:
    client, gateway, pid = setup(tmp_path)
    response = client.post("/checkout", json={"items": [item(pid)]})
    assert response.json() == {"url": "https://checkout.stripe.com/c/test"}
    lines, success, cancel = gateway.calls[0]
    assert lines == [OrderLine("Tee", "M / Black", 4800, 2)]
    assert success == "http://localhost:5173/checkout/success?session_id={CHECKOUT_SESSION_ID}"
    assert cancel == "http://localhost:5173/cart"


def test_tampered_or_stale_bags_are_refused(tmp_path: Path) -> None:
    client, gateway, pid = setup(tmp_path)
    bad = [
        item(pid, price_cents=1),
        item(pid, quantity=0),
        item(pid, quantity=11),
        item(pid, size="XXL"),
        item(pid, color="Pink"),
        item("gone"),
    ]
    for entry in bad:
        assert client.post("/checkout", json={"items": [entry]}).status_code == 422, entry
    assert client.post("/checkout", json={"items": []}).status_code == 422
    assert gateway.calls == []


def test_checkout_is_off_without_a_stripe_key(tmp_path: Path) -> None:
    app = create_app(Settings("dev", (), "INFO", catalog_db=str(tmp_path / "c.db")))
    response = TestClient(app).post("/checkout", json={"items": [item("a")]})
    assert response.status_code == 503


def test_development_refuses_live_keys(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("ASTROVA_ENV", "dev")
    monkeypatch.setenv("STRIPE_SECRET_KEY", "sk_live_abc")
    with pytest.raises(ValueError):
        load_settings()
    monkeypatch.setenv("STRIPE_SECRET_KEY", "sk_test_abc")
    assert "sk_test_abc" not in repr(load_settings())


def test_stripe_is_asked_correctly_and_its_errors_are_hidden(monkeypatch: pytest.MonkeyPatch) -> None:
    gateway = StripeGateway("sk_test_x")
    sent: dict[str, Any] = {}

    def create(params: dict[str, Any]) -> Any:
        sent.update(params)
        raise stripe.StripeError("account acct_123 is restricted")

    monkeypatch.setattr(gateway._client.v1.checkout.sessions, "create", create)
    with pytest.raises(ServiceUnavailableError) as error:
        gateway.create_checkout([OrderLine("Tee", "M / Black", 4800, 1)], "https://a/s", "https://a/c")
    assert "acct_123" not in error.value.message
    assert sent["line_items"][0]["price_data"]["unit_amount"] == 4800
    assert sent["mode"] == "payment"


def test_cannot_buy_more_than_is_in_stock(tmp_path: Path) -> None:
    client, gateway, pid = setup(tmp_path)  # 5 in stock
    for items in ([item(pid, quantity=6)], [item(pid, quantity=3), item(pid, quantity=3)]):
        response = client.post("/checkout", json={"items": items})
        assert response.status_code == 422
        assert "sold out or low" in response.json()["error"]["message"]
    assert gateway.calls == []
ASTROVA_EOF

cat > backend/tests/test_subscribe.py <<'ASTROVA_EOF'
import sqlite3
from pathlib import Path

from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.main import create_app


def make_client(db: Path | str) -> TestClient:
    return TestClient(create_app(Settings("dev", (), "INFO", str(db))))


def saved(db: Path) -> list[str]:
    connection = sqlite3.connect(db)
    try:
        return [row[0] for row in connection.execute("SELECT email FROM subscribers")]
    finally:
        connection.close()


def test_signup_is_saved_once_in_lowercase(tmp_path: Path) -> None:
    db = tmp_path / "s.db"
    client = make_client(db)
    first = client.post("/subscribe", json={"email": "Fan@Example.com"})
    again = client.post("/subscribe", json={"email": "fan@example.com"})
    assert first.status_code == again.status_code == 200
    assert first.json() == again.json()  # a repeat looks the same from outside
    assert saved(db) == ["fan@example.com"]


def test_bad_email_is_rejected(tmp_path: Path) -> None:
    response = make_client(tmp_path / "s.db").post("/subscribe", json={"email": "nope"})
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "invalid_request"


def test_bot_is_ignored(tmp_path: Path) -> None:
    db = tmp_path / "s.db"
    body = {"email": "bot@example.com", "website": "http://spam"}
    assert make_client(db).post("/subscribe", json=body).status_code == 200
    assert not db.exists()


def test_signups_are_off_without_a_store() -> None:
    response = make_client("").post("/subscribe", json={"email": "fan@example.com"})
    assert response.status_code == 503


def test_prod_has_no_file_database_by_default(monkeypatch) -> None:
    monkeypatch.setenv("ASTROVA_ENV", "prod")
    monkeypatch.delenv("ASTROVA_SUBSCRIBERS_DB", raising=False)
    assert load_settings().subscribers_db == ""
ASTROVA_EOF

cat > frontend/package.json <<'ASTROVA_EOF'
{
  "name": "astrova-storefront",
  "private": true,
  "version": "0.1.0",
  "type": "module",
  "engines": {
    "node": "^22.12.0 || >=24.0.0"
  },
  "scripts": {
    "dev": "vite",
    "build": "tsc --noEmit && vite build",
    "preview": "vite preview",
    "test": "vitest run"
  },
  "dependencies": {
    "@fontsource/cormorant-garamond": "6.0.0",
    "@fontsource/jost": "6.0.0",
    "react": "19.3.1",
    "react-dom": "19.3.1",
    "simple-icons": "16.41.0"
  },
  "devDependencies": {
    "@testing-library/dom": "10.4.2",
    "@testing-library/jest-dom": "8.0.0",
    "@testing-library/react": "16.3.3",
    "@types/react": "19.3.4",
    "@types/react-dom": "19.3.0",
    "@vitejs/plugin-react": "6.4.0",
    "jsdom": "31.3.0",
    "typescript": "7.1.2",
    "vite": "8.4.6",
    "vitest": "5.1.2"
  }
}
ASTROVA_EOF

cat > frontend/src/App.test.tsx <<'ASTROVA_EOF'
import { render, screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import App from "./App";

describe("App", () => {
  it("names the brand and its tagline", () => {
    render(<App />);
    const main = within(screen.getByRole("main")); // the footer repeats the tagline
    expect(main.getByRole("heading", { level: 1, name: "ASTROVA DEPT." })).toBeInTheDocument();
    expect(main.getByText("See beyond reality.")).toBeInTheDocument();
    expect(main.getByRole("link", { name: "Shop Now" })).toHaveAttribute("href", "/shop");
  });

  it("shows the three main choices in the top bar", () => {
    render(<App />);
    const header = within(screen.getByRole("navigation", { name: "Main" }));
    for (const name of ["Men", "Women", "Collections"]) {
      expect(header.getByRole("button", { name })).toBeInTheDocument();
    }
  });
});
ASTROVA_EOF

cat > frontend/src/App.tsx <<'ASTROVA_EOF'
import { useEffect } from "react";
import Footer from "./components/Footer";
import Header from "./components/Header";
import Hero from "./components/Hero";
import About from "./pages/About";
import Admin from "./pages/Admin";
import Cart from "./pages/Cart";
import CheckoutSuccess from "./pages/CheckoutSuccess";
import ProductPage from "./pages/ProductPage";
import Shop from "./pages/Shop";
import { useAnimations } from "./preferences";

export default function App() {
  // One switch for every CSS animation: the stylesheet turns them off when this says so
  const animations = useAnimations();
  useEffect(() => {
    document.documentElement.dataset.motion = animations ? "on" : "off";
  }, [animations]);

  // Every link is a normal page load, so reading the address once is enough for now
  const path = window.location.pathname;
  if (path.startsWith("/admin")) return <Admin />;
  const page = path.startsWith("/checkout/success") ? <CheckoutSuccess />
    : path.startsWith("/cart") ? <Cart />
    : path === "/about" || path === "/about/" ? <About />
    : path.startsWith("/product/") ? <ProductPage />
    : /^\/(shop|collections)(\/|$)/.test(path) ? <Shop />
    : <Hero />;

  // On the home page the header and hero together fill the first screen
  const home = page.type === Hero;

  return (
    <>
      <div className={home ? "first-screen" : "page"}>
        <Header />
        {page}
      </div>
      <Footer />
    </>
  );
}
ASTROVA_EOF

cat > frontend/src/api/admin.ts <<'ASTROVA_EOF'
const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export interface Metrics {
  total: number;
  last_7_days: number;
  daily: { date: string; count: number }[];
}

/** Sent as a header, never in the URL (URLs get logged). Encoded so any character works. */
export const adminHeaders = (password: string): Record<string, string> => ({
  Authorization: `Bearer ${encodeURIComponent(password)}`,
});

/** The server checks the token; the page never decides who is an admin. */
export async function fetchMetrics(password: string): Promise<Metrics> {
  const response = await fetch(`${API_URL}/admin/metrics`, {
    headers: adminHeaders(password),
  });
  if (response.status === 401) throw new Error("That password isn't right.");
  if (response.status === 503) throw new Error("Admin isn't set up on the server yet.");
  if (!response.ok) throw new Error("Couldn't load metrics.");
  return (await response.json()) as Metrics;
}
ASTROVA_EOF

cat > frontend/src/api/checkout.test.ts <<'ASTROVA_EOF'
import { afterEach, describe, expect, it, vi } from "vitest";
import { startCheckout } from "./products";

afterEach(() => vi.unstubAllGlobals());

const line = { productId: "a", size: "M", color: "Black", quantity: 2 };

describe("startCheckout", () => {
  it("sends what was picked, never a price", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => ({ url: "https://checkout.stripe.com/x" }) });
    vi.stubGlobal("fetch", fetchMock);
    expect(await startCheckout([line])).toBe("https://checkout.stripe.com/x");
    expect(JSON.parse(fetchMock.mock.calls[0]![1].body)).toEqual({
      items: [{ product_id: "a", size: "M", color: "Black", quantity: 2 }],
    });
  });

  it("passes on the server's message", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({
      ok: false, json: async () => ({ error: { message: "Payments aren't connected yet." } }),
    }));
    await expect(startCheckout([line])).rejects.toThrow("Payments aren't connected yet.");
  });
});
ASTROVA_EOF

cat > frontend/src/api/products.ts <<'ASTROVA_EOF'
import type { CategorySlug } from "../navigation";
import { adminHeaders } from "./admin";

const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

export type Department = "men" | "women" | "unisex";

export interface Variant {
  size: string;
  color: string;
  quantity: number;
}

export interface ProductChanges {
  name: string;
  price: string;
  sizes: string[];
  colors: string[];
  inventory: Variant[];
}

export const stockOf = (product: Product, size: string, color: string): number =>
  product.inventory?.find((v) => v.size === size && v.color === color)?.quantity ?? 0;

export interface Product {
  id: string;
  name: string;
  department: Department;
  category: CategorySlug;
  price_cents: number;
  sizes: string[];
  colors: string[];
  collection: string;
  images: string[];
  image_colors?: string[]; // same order as images; "" is a photo for any color
  inventory: Variant[];
}

export const imageUrl = (name: string): string => `${API_URL}/products/images/${encodeURIComponent(name)}`;

export const formatPrice = (cents: number): string =>
  new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" }).format(cents / 100);

export async function fetchProducts(filters: Record<string, string> = {}): Promise<Product[]> {
  const query = new URLSearchParams(filters).toString();
  const response = await fetch(`${API_URL}/products${query ? `?${query}` : ""}`);
  if (!response.ok) throw new Error("The shop isn't available right now.");
  const body: unknown = await response.json();
  // A wrong address can answer with something else; fail politely instead of crashing the page
  if (!Array.isArray(body)) throw new Error("The shop isn't available right now.");
  return body as Product[];
}

/** The server's own message is shown, so the admin knows which field to fix. */
async function failure(response: Response, fallback: string): Promise<Error> {
  const body = (await response.json().catch(() => null)) as { error?: { message?: string } } | null;
  return new Error(body?.error?.message ?? fallback);
}

export async function createProduct(password: string, form: FormData): Promise<Product> {
  const response = await fetch(`${API_URL}/admin/products`, {
    method: "POST",
    headers: adminHeaders(password), // the browser sets the upload's Content-Type itself
    body: form,
  });
  if (!response.ok) throw await failure(response, "Couldn't save the product.");
  return (await response.json()) as Product;
}

export async function deleteProduct(password: string, id: string): Promise<void> {
  const response = await fetch(`${API_URL}/admin/products/${encodeURIComponent(id)}`, {
    method: "DELETE",
    headers: adminHeaders(password),
  });
  if (!response.ok) throw await failure(response, "Couldn't delete the product.");
}

/** Returns the Stripe payment page to go to. Only choices are sent; the server sets prices. */
export async function startCheckout(
  lines: readonly { productId: string; size: string; color: string; quantity: number }[],
): Promise<string> {
  const response = await fetch(`${API_URL}/checkout`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      items: lines.map(({ productId, size, color, quantity }) => ({ product_id: productId, size, color, quantity })),
    }),
  });
  if (!response.ok) throw await failure(response, "Checkout isn't available right now.");
  return ((await response.json()) as { url: string }).url;
}

export async function updateProduct(password: string, id: string, changes: ProductChanges): Promise<Product> {
  const response = await fetch(`${API_URL}/admin/products/${encodeURIComponent(id)}`, {
    method: "PATCH",
    headers: { ...adminHeaders(password), "Content-Type": "application/json" },
    body: JSON.stringify(changes),
  });
  if (!response.ok) throw await failure(response, "Couldn't save the changes.");
  return (await response.json()) as Product;
}

export async function fetchCollections(): Promise<string[]> {
  const response = await fetch(`${API_URL}/collections`);
  const body: unknown = response.ok ? await response.json() : null;
  if (!Array.isArray(body) || !body.every((n) => typeof n === "string")) throw new Error("Couldn't load collections.");
  return body;
}

async function adminJson(password: string, path: string, method: string, body?: unknown): Promise<void> {
  const response = await fetch(`${API_URL}/admin/${path}`, {
    method,
    headers: { ...adminHeaders(password), ...(body ? { "Content-Type": "application/json" } : {}) },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  if (!response.ok) throw await failure(response, "Couldn't update the collection.");
}

export const createCollection = (password: string, name: string) =>
  adminJson(password, "collections", "POST", { name });

export const renameCollection = (password: string, name: string, newName: string) =>
  adminJson(password, "collections", "PATCH", { name, new_name: newName });

export const deleteCollection = (password: string, name: string) =>
  adminJson(password, `collections?${new URLSearchParams({ name })}`, "DELETE");

/** An empty collection name takes the product out. */
export const setProductCollection = (password: string, id: string, collection: string) =>
  adminJson(password, `products/${encodeURIComponent(id)}/collection`, "PUT", { collection });

/** The photos uploaded for one color, first one first. Empty color: the untagged photos. */
export const photosFor = (product: Product, color: string): string[] =>
  product.images.filter((_, i) => (product.image_colors?.[i] ?? "") === color);

async function changePhotos(password: string, path: string, method: string, body?: FormData): Promise<void> {
  const response = await fetch(`${API_URL}/admin/products/${path}`, {
    method,
    headers: adminHeaders(password),
    ...(body ? { body } : {}),
  });
  if (!response.ok) throw await failure(response, "Couldn't update the photos.");
}

export function addProductPhotos(password: string, id: string, color: string, files: File[]): Promise<void> {
  const form = new FormData();
  form.append("color", color);
  files.forEach((file) => form.append("images", file));
  return changePhotos(password, `${encodeURIComponent(id)}/images`, "POST", form);
}

export const makeMainPhoto = (password: string, id: string, name: string) =>
  changePhotos(password, `${encodeURIComponent(id)}/images/${encodeURIComponent(name)}/main`, "PUT");

export const deleteProductPhoto = (password: string, id: string, name: string) =>
  changePhotos(password, `${encodeURIComponent(id)}/images/${encodeURIComponent(name)}`, "DELETE");
ASTROVA_EOF

cat > frontend/src/api/subscribe.ts <<'ASTROVA_EOF'
// "/api" is forwarded to the backend by Vite (see vite.config.ts)
const API_URL: string = import.meta.env.VITE_API_URL ?? "/api";

/** Sends a signup. Throws if the server didn't accept it. */
export async function subscribe(email: string, website: string): Promise<void> {
  const response = await fetch(`${API_URL}/subscribe`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email, website }),
  });
  if (!response.ok) throw new Error(`Signup failed: ${response.status}`);
}
ASTROVA_EOF

cat > frontend/src/assets/galaxy-horizontal-still.svg <<'ASTROVA_EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 120" preserveAspectRatio="none">
<defs><radialGradient id="g"><stop offset="0" stop-color="#dfe3ee" stop-opacity=".55"/><stop offset="1" stop-color="#dfe3ee" stop-opacity="0"/></radialGradient></defs>
<style>.glint{opacity:0}</style>
<ellipse cx="500" cy="60" rx="500" ry="46" fill="url(#g)" opacity="0.3"/>
<ellipse cx="500" cy="60" rx="470" ry="14" fill="url(#g)" opacity="0.55"/>
<g class="core"><ellipse cx="500" cy="60" rx="500" ry="2" fill="url(#g)" opacity="0.9"/></g>
<g class="n"><ellipse cx="175.0515778673325" cy="52.55985447741786" rx="39.050950435470114" ry="12.533658707664273" fill="url(#g)" opacity="0.28"/></g>
<g class="n"><ellipse cx="449.5707195834133" cy="58.29358442063037" rx="60.44614399136522" ry="8.811984946845895" fill="url(#g)" opacity="0.16"/></g>
<g class="n"><ellipse cx="748.407614750749" cy="64.05107876715776" rx="35.4427808006319" ry="8.977975930044664" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="421.4771607345929" cy="63.99054430529555" rx="86.86253654742035" ry="16.784065113678253" fill="url(#g)" opacity="0.27"/></g>
<g class="n"><ellipse cx="340.10305761207394" cy="62.46962519368705" rx="32.794960837065375" ry="21.66757147830088" fill="url(#g)" opacity="0.32"/></g>
<g class="n"><ellipse cx="562.0161243834743" cy="63.15323581487368" rx="78.96758154720189" ry="12.31874553742708" fill="url(#g)" opacity="0.19"/></g>
<g class="n"><ellipse cx="167.7196209797256" cy="65.0566299602572" rx="52.34385256354388" ry="16.94478856496658" fill="url(#g)" opacity="0.26"/></g>
<g class="n"><ellipse cx="565.0270162658055" cy="61.987418028557535" rx="55.65553834016417" ry="17.525599624545002" fill="url(#g)" opacity="0.21"/></g>
<g class="n"><ellipse cx="651.2357696344742" cy="60.3877948624477" rx="47.98601981182094" ry="14.344581269190854" fill="url(#g)" opacity="0.31"/></g>
<g class="n"><ellipse cx="338.8327013165417" cy="70.44994879845657" rx="82.50824973440574" ry="15.35275105336032" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="695.4271064695895" cy="65.354685518568" rx="37.083946695297726" ry="21.72244786489615" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="555.4997146108118" cy="67.56673433925931" rx="70.09295139206371" ry="8.548901598664127" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="571.721106599814" cy="52.25908538231329" rx="48.8248507708858" ry="20.256689365632436" fill="url(#g)" opacity="0.29"/></g>
<g class="n"><ellipse cx="624.7556761607526" cy="55.751031259073045" rx="86.68086570647625" ry="19.75954892717558" fill="url(#g)" opacity="0.24"/></g>
<circle class="t2" cx="69.5" cy="53.5" r="1" fill="#e6e9f2" opacity="0.15"/>
<circle class="t2" cx="388.1" cy="39.3" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="462.5" cy="63.7" r="0.6" fill="#e6e9f2" opacity="0.67"/>
<circle class="t0" cx="136.8" cy="66.5" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="864.0" cy="74.3" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="812.9" cy="67.9" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t0" cx="976.7" cy="54.0" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="158.3" cy="46.6" r="0.6" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="824.5" cy="65.0" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t1" cx="607.6" cy="71.1" r="0.6" fill="#e6e9f2" opacity="0.56"/>
<circle class="t0" cx="515.2" cy="43.3" r="1" fill="#e6e9f2" opacity="0.77"/>
<circle class="t2" cx="774.4" cy="44.8" r="1.4" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="401.0" cy="76.9" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="214.6" cy="72.9" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="61.5" cy="68.6" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="78.9" cy="60.0" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="631.7" cy="79.6" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="488.3" cy="54.4" r="1" fill="#e6e9f2" opacity="0.53"/>
<circle class="t1" cx="94.2" cy="71.0" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="168.2" cy="68.2" r="0.6" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="527.7" cy="71.4" r="1.4" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="640.1" cy="75.0" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="900.1" cy="53.4" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="228.6" cy="68.4" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="735.1" cy="62.6" r="0.5" fill="#e6e9f2" opacity="0.55"/>
<circle class="t1" cx="784.3" cy="77.9" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="603.0" cy="44.8" r="0.8" fill="#e6e9f2" opacity="0.7"/>
<circle class="t0" cx="367.3" cy="82.6" r="0.5" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="202.8" cy="65.9" r="0.5" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="649.9" cy="80.1" r="0.5" fill="#e6e9f2" opacity="0.58"/>
<circle class="t0" cx="127.5" cy="41.9" r="1" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="435.2" cy="75.2" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="937.2" cy="57.1" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t0" cx="176.6" cy="43.5" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="896.8" cy="62.9" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="353.4" cy="52.1" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="24.0" cy="81.4" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t0" cx="864.3" cy="56.0" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="297.1" cy="61.2" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="138.5" cy="79.9" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="659.2" cy="67.2" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t0" cx="523.0" cy="43.4" r="1" fill="#e6e9f2" opacity="0.69"/>
<circle class="t0" cx="606.4" cy="61.4" r="1" fill="#e6e9f2" opacity="0.52"/>
<circle class="t0" cx="127.9" cy="51.6" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="530.1" cy="34.2" r="0.5" fill="#e6e9f2" opacity="0.38"/>
<circle class="t0" cx="281.4" cy="62.9" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="37.3" cy="64.3" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="604.0" cy="56.6" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="532.6" cy="24.6" r="1.4" fill="#e6e9f2" opacity="0.74"/>
<circle class="t1" cx="933.3" cy="64.9" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="208.5" cy="45.3" r="1" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="667.7" cy="65.0" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t2" cx="306.7" cy="78.7" r="0.8" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="875.2" cy="78.1" r="0.6" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="102.2" cy="66.7" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t2" cx="432.9" cy="54.1" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="201.8" cy="50.0" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t0" cx="441.6" cy="81.8" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="621.4" cy="54.5" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="276.5" cy="59.6" r="0.8" fill="#e6e9f2" opacity="0.47"/>
<circle class="t1" cx="813.4" cy="73.2" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="910.8" cy="41.7" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="97.7" cy="81.4" r="0.5" fill="#e6e9f2" opacity="0.16"/>
<circle class="t0" cx="26.5" cy="68.1" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t1" cx="849.1" cy="87.3" r="0.5" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="552.0" cy="72.2" r="1.4" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="526.4" cy="60.5" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="207.7" cy="67.2" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="211.8" cy="38.9" r="0.8" fill="#e6e9f2" opacity="0.42"/>
<circle class="t0" cx="984.6" cy="67.5" r="0.5" fill="#e6e9f2" opacity="0.07"/>
<circle class="t0" cx="505.5" cy="77.9" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="812.5" cy="57.5" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="881.0" cy="72.6" r="0.6" fill="#e6e9f2" opacity="0.2"/>
<circle class="t2" cx="825.6" cy="57.6" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="350.6" cy="67.5" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t2" cx="64.3" cy="62.7" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="667.1" cy="57.8" r="0.5" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="164.4" cy="70.9" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="952.6" cy="78.6" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="313.4" cy="56.8" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="384.0" cy="42.5" r="0.6" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="14.9" cy="62.8" r="0.5" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="585.1" cy="50.0" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="948.5" cy="67.8" r="1.4" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="329.6" cy="68.5" r="1.4" fill="#e6e9f2" opacity="0.47"/>
<circle class="t2" cx="52.9" cy="59.2" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="729.2" cy="63.1" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="806.6" cy="52.4" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="707.0" cy="80.7" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="634.4" cy="54.1" r="1" fill="#e6e9f2" opacity="0.6"/>
<circle class="t2" cx="557.4" cy="45.4" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t0" cx="13.2" cy="44.9" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="100.1" cy="35.5" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="839.2" cy="56.0" r="0.6" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="646.9" cy="31.9" r="1" fill="#e6e9f2" opacity="0.62"/>
<circle class="t0" cx="291.6" cy="67.1" r="1.4" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="204.3" cy="49.1" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="140.8" cy="52.1" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="963.1" cy="68.5" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="289.8" cy="66.2" r="1" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="983.4" cy="47.6" r="1" fill="#e6e9f2" opacity="0.07"/>
<circle class="t2" cx="459.8" cy="56.1" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t0" cx="389.1" cy="90.0" r="1.4" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="742.5" cy="42.7" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="813.8" cy="28.7" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="889.8" cy="58.3" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t1" cx="13.5" cy="43.6" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t0" cx="378.6" cy="60.9" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="745.7" cy="64.0" r="0.5" fill="#e6e9f2" opacity="0.5"/>
<circle class="t1" cx="294.0" cy="53.6" r="0.5" fill="#e6e9f2" opacity="0.34"/>
<circle class="t1" cx="988.8" cy="48.0" r="0.8" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="285.0" cy="52.5" r="0.8" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="155.9" cy="75.8" r="0.6" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="779.4" cy="57.1" r="0.5" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="628.3" cy="90.5" r="0.6" fill="#e6e9f2" opacity="0.55"/>
<circle class="t2" cx="58.5" cy="41.5" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="747.6" cy="52.4" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="472.7" cy="50.3" r="0.8" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="734.3" cy="71.5" r="0.6" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="556.2" cy="58.3" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="168.4" cy="68.5" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="898.1" cy="91.5" r="1" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="198.6" cy="71.6" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="263.2" cy="67.4" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t2" cx="744.7" cy="46.8" r="0.6" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="341.4" cy="68.1" r="1" fill="#e6e9f2" opacity="0.32"/>
<circle class="t2" cx="958.3" cy="72.5" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="888.9" cy="72.6" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="433.2" cy="49.5" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="705.3" cy="85.5" r="1.4" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="81.7" cy="91.2" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="253.5" cy="45.4" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="521.9" cy="45.2" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="771.3" cy="27.5" r="0.6" fill="#e6e9f2" opacity="0.23"/>
<circle class="t0" cx="911.5" cy="52.2" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="438.7" cy="49.9" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="523.9" cy="47.1" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="536.7" cy="52.6" r="0.8" fill="#e6e9f2" opacity="0.78"/>
<circle class="t0" cx="641.7" cy="72.7" r="1.4" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="951.4" cy="48.6" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="200.2" cy="76.2" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="425.8" cy="45.7" r="0.6" fill="#e6e9f2" opacity="0.49"/>
<circle class="t1" cx="691.9" cy="57.2" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="296.3" cy="46.1" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="960.5" cy="49.5" r="1" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="755.3" cy="85.7" r="0.5" fill="#e6e9f2" opacity="0.51"/>
<circle class="t1" cx="495.8" cy="64.1" r="0.5" fill="#e6e9f2" opacity="0.81"/>
<circle class="t1" cx="153.5" cy="69.8" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="964.6" cy="63.1" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="890.2" cy="63.8" r="0.5" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="923.0" cy="55.4" r="1" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="661.1" cy="68.4" r="0.8" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="443.6" cy="64.7" r="0.8" fill="#e6e9f2" opacity="0.46"/>
<circle class="t2" cx="877.5" cy="63.8" r="0.6" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="763.4" cy="50.2" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="201.8" cy="85.3" r="1" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="367.0" cy="63.0" r="0.6" fill="#e6e9f2" opacity="0.59"/>
<circle class="t0" cx="761.3" cy="57.8" r="1" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="71.3" cy="70.1" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="342.3" cy="54.4" r="0.8" fill="#e6e9f2" opacity="0.63"/>
<circle class="t1" cx="614.6" cy="58.2" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="717.1" cy="83.8" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="239.2" cy="22.9" r="0.8" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="808.5" cy="65.8" r="1" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="796.5" cy="58.0" r="1.4" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="854.0" cy="32.2" r="0.8" fill="#e6e9f2" opacity="0.34"/>
<circle class="t0" cx="593.8" cy="45.1" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="646.6" cy="58.9" r="1.4" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="167.5" cy="53.7" r="0.8" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="214.2" cy="63.1" r="1" fill="#e6e9f2" opacity="0.48"/>
<circle class="t1" cx="962.7" cy="63.7" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="240.2" cy="67.1" r="0.5" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="298.0" cy="57.8" r="0.8" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="252.5" cy="71.6" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="876.5" cy="48.2" r="0.8" fill="#e6e9f2" opacity="0.37"/>
<circle class="t0" cx="507.2" cy="53.7" r="0.5" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="981.1" cy="73.6" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="49.6" cy="70.2" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t0" cx="195.8" cy="79.6" r="0.8" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="184.2" cy="56.6" r="0.8" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="661.5" cy="81.4" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="46.7" cy="60.9" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="989.9" cy="83.7" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="410.8" cy="65.8" r="0.6" fill="#e6e9f2" opacity="0.54"/>
<circle class="t1" cx="86.4" cy="77.2" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t2" cx="789.9" cy="63.4" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="533.3" cy="51.4" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t1" cx="664.5" cy="47.6" r="0.5" fill="#e6e9f2" opacity="0.33"/>
<circle class="t1" cx="565.2" cy="50.3" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="406.9" cy="72.2" r="1" fill="#e6e9f2" opacity="0.68"/>
<circle class="t1" cx="425.3" cy="66.6" r="1" fill="#e6e9f2" opacity="0.63"/>
<circle class="t0" cx="137.4" cy="46.2" r="1.4" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="800.3" cy="44.4" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="351.0" cy="71.8" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="75.8" cy="41.3" r="0.8" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="934.2" cy="76.8" r="0.8" fill="#e6e9f2" opacity="0.1"/>
<circle class="t2" cx="917.6" cy="35.2" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="849.5" cy="81.0" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="202.2" cy="40.9" r="1" fill="#e6e9f2" opacity="0.45"/>
<circle class="t1" cx="163.3" cy="63.3" r="0.5" fill="#e6e9f2" opacity="0.17"/>
<circle class="t2" cx="961.3" cy="63.9" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="327.7" cy="51.0" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="842.0" cy="63.8" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="391.4" cy="38.6" r="1" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="185.2" cy="103.9" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="616.2" cy="61.0" r="0.6" fill="#e6e9f2" opacity="0.61"/>
<circle class="t1" cx="402.3" cy="72.9" r="0.5" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="504.3" cy="65.8" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="137.7" cy="71.5" r="1.4" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="747.0" cy="53.9" r="0.6" fill="#e6e9f2" opacity="0.17"/>
<circle class="t0" cx="75.1" cy="42.6" r="0.6" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="878.0" cy="44.9" r="0.6" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="716.7" cy="65.1" r="0.8" fill="#e6e9f2" opacity="0.23"/>
<circle class="t1" cx="888.6" cy="87.9" r="1" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="502.2" cy="69.0" r="1.4" fill="#e6e9f2" opacity="0.55"/>
<circle class="t0" cx="322.7" cy="55.1" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="168.0" cy="80.9" r="0.6" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="269.1" cy="51.2" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="362.6" cy="73.3" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="535.0" cy="46.3" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="980.7" cy="47.5" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t0" cx="613.1" cy="53.4" r="0.8" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="258.6" cy="32.3" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="742.2" cy="26.9" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="623.1" cy="47.6" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="610.3" cy="67.1" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="565.8" cy="54.0" r="0.6" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="305.1" cy="77.2" r="0.6" fill="#e6e9f2" opacity="0.33"/>
<circle class="t0" cx="821.9" cy="61.4" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="72.4" cy="62.1" r="0.8" fill="#e6e9f2" opacity="0.18"/>
<g class="glint"><ellipse cx="500" cy="60" rx="130" ry="9" fill="url(#g)" opacity="1"/></g>
</svg>
ASTROVA_EOF

cat > frontend/src/assets/galaxy-horizontal.svg <<'ASTROVA_EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 120" preserveAspectRatio="none">
<defs><radialGradient id="g"><stop offset="0" stop-color="#dfe3ee" stop-opacity=".55"/><stop offset="1" stop-color="#dfe3ee" stop-opacity="0"/></radialGradient></defs>
<style>@media (prefers-reduced-motion: no-preference){.t0,.t1,.t2{animation:tw 3.2s ease-in-out infinite}.t1{animation-delay:-1.1s;animation-duration:4.1s}.t2{animation-delay:-2.3s;animation-duration:2.6s}.n{animation:dr 7s ease-in-out infinite alternate}.core{animation:br 5s ease-in-out infinite alternate}.glint{animation:gl 6s linear infinite}}.glint{opacity:0}@keyframes tw{50%{opacity:.05}}@keyframes br{from{opacity:.45}to{opacity:1}}@keyframes dr{from{transform:translate(-45px,0px)}to{transform:translate(45px,0px)}}@keyframes gl{0%{opacity:0;transform:translate(-430px,0px)}15%,80%{opacity:1}100%{opacity:0;transform:translate(430px,0px)}}</style>
<ellipse cx="500" cy="60" rx="500" ry="46" fill="url(#g)" opacity="0.3"/>
<ellipse cx="500" cy="60" rx="470" ry="14" fill="url(#g)" opacity="0.55"/>
<g class="core"><ellipse cx="500" cy="60" rx="500" ry="2" fill="url(#g)" opacity="0.9"/></g>
<g class="n"><ellipse cx="175.0515778673325" cy="52.55985447741786" rx="39.050950435470114" ry="12.533658707664273" fill="url(#g)" opacity="0.28"/></g>
<g class="n"><ellipse cx="449.5707195834133" cy="58.29358442063037" rx="60.44614399136522" ry="8.811984946845895" fill="url(#g)" opacity="0.16"/></g>
<g class="n"><ellipse cx="748.407614750749" cy="64.05107876715776" rx="35.4427808006319" ry="8.977975930044664" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="421.4771607345929" cy="63.99054430529555" rx="86.86253654742035" ry="16.784065113678253" fill="url(#g)" opacity="0.27"/></g>
<g class="n"><ellipse cx="340.10305761207394" cy="62.46962519368705" rx="32.794960837065375" ry="21.66757147830088" fill="url(#g)" opacity="0.32"/></g>
<g class="n"><ellipse cx="562.0161243834743" cy="63.15323581487368" rx="78.96758154720189" ry="12.31874553742708" fill="url(#g)" opacity="0.19"/></g>
<g class="n"><ellipse cx="167.7196209797256" cy="65.0566299602572" rx="52.34385256354388" ry="16.94478856496658" fill="url(#g)" opacity="0.26"/></g>
<g class="n"><ellipse cx="565.0270162658055" cy="61.987418028557535" rx="55.65553834016417" ry="17.525599624545002" fill="url(#g)" opacity="0.21"/></g>
<g class="n"><ellipse cx="651.2357696344742" cy="60.3877948624477" rx="47.98601981182094" ry="14.344581269190854" fill="url(#g)" opacity="0.31"/></g>
<g class="n"><ellipse cx="338.8327013165417" cy="70.44994879845657" rx="82.50824973440574" ry="15.35275105336032" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="695.4271064695895" cy="65.354685518568" rx="37.083946695297726" ry="21.72244786489615" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="555.4997146108118" cy="67.56673433925931" rx="70.09295139206371" ry="8.548901598664127" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="571.721106599814" cy="52.25908538231329" rx="48.8248507708858" ry="20.256689365632436" fill="url(#g)" opacity="0.29"/></g>
<g class="n"><ellipse cx="624.7556761607526" cy="55.751031259073045" rx="86.68086570647625" ry="19.75954892717558" fill="url(#g)" opacity="0.24"/></g>
<circle class="t2" cx="69.5" cy="53.5" r="1" fill="#e6e9f2" opacity="0.15"/>
<circle class="t2" cx="388.1" cy="39.3" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="462.5" cy="63.7" r="0.6" fill="#e6e9f2" opacity="0.67"/>
<circle class="t0" cx="136.8" cy="66.5" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="864.0" cy="74.3" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="812.9" cy="67.9" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t0" cx="976.7" cy="54.0" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="158.3" cy="46.6" r="0.6" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="824.5" cy="65.0" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t1" cx="607.6" cy="71.1" r="0.6" fill="#e6e9f2" opacity="0.56"/>
<circle class="t0" cx="515.2" cy="43.3" r="1" fill="#e6e9f2" opacity="0.77"/>
<circle class="t2" cx="774.4" cy="44.8" r="1.4" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="401.0" cy="76.9" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="214.6" cy="72.9" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="61.5" cy="68.6" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="78.9" cy="60.0" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="631.7" cy="79.6" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="488.3" cy="54.4" r="1" fill="#e6e9f2" opacity="0.53"/>
<circle class="t1" cx="94.2" cy="71.0" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="168.2" cy="68.2" r="0.6" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="527.7" cy="71.4" r="1.4" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="640.1" cy="75.0" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="900.1" cy="53.4" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="228.6" cy="68.4" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="735.1" cy="62.6" r="0.5" fill="#e6e9f2" opacity="0.55"/>
<circle class="t1" cx="784.3" cy="77.9" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="603.0" cy="44.8" r="0.8" fill="#e6e9f2" opacity="0.7"/>
<circle class="t0" cx="367.3" cy="82.6" r="0.5" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="202.8" cy="65.9" r="0.5" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="649.9" cy="80.1" r="0.5" fill="#e6e9f2" opacity="0.58"/>
<circle class="t0" cx="127.5" cy="41.9" r="1" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="435.2" cy="75.2" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="937.2" cy="57.1" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t0" cx="176.6" cy="43.5" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="896.8" cy="62.9" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="353.4" cy="52.1" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="24.0" cy="81.4" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t0" cx="864.3" cy="56.0" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="297.1" cy="61.2" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="138.5" cy="79.9" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="659.2" cy="67.2" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t0" cx="523.0" cy="43.4" r="1" fill="#e6e9f2" opacity="0.69"/>
<circle class="t0" cx="606.4" cy="61.4" r="1" fill="#e6e9f2" opacity="0.52"/>
<circle class="t0" cx="127.9" cy="51.6" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="530.1" cy="34.2" r="0.5" fill="#e6e9f2" opacity="0.38"/>
<circle class="t0" cx="281.4" cy="62.9" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="37.3" cy="64.3" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="604.0" cy="56.6" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="532.6" cy="24.6" r="1.4" fill="#e6e9f2" opacity="0.74"/>
<circle class="t1" cx="933.3" cy="64.9" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="208.5" cy="45.3" r="1" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="667.7" cy="65.0" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t2" cx="306.7" cy="78.7" r="0.8" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="875.2" cy="78.1" r="0.6" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="102.2" cy="66.7" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t2" cx="432.9" cy="54.1" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="201.8" cy="50.0" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t0" cx="441.6" cy="81.8" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="621.4" cy="54.5" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="276.5" cy="59.6" r="0.8" fill="#e6e9f2" opacity="0.47"/>
<circle class="t1" cx="813.4" cy="73.2" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="910.8" cy="41.7" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="97.7" cy="81.4" r="0.5" fill="#e6e9f2" opacity="0.16"/>
<circle class="t0" cx="26.5" cy="68.1" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t1" cx="849.1" cy="87.3" r="0.5" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="552.0" cy="72.2" r="1.4" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="526.4" cy="60.5" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="207.7" cy="67.2" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="211.8" cy="38.9" r="0.8" fill="#e6e9f2" opacity="0.42"/>
<circle class="t0" cx="984.6" cy="67.5" r="0.5" fill="#e6e9f2" opacity="0.07"/>
<circle class="t0" cx="505.5" cy="77.9" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="812.5" cy="57.5" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="881.0" cy="72.6" r="0.6" fill="#e6e9f2" opacity="0.2"/>
<circle class="t2" cx="825.6" cy="57.6" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="350.6" cy="67.5" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t2" cx="64.3" cy="62.7" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="667.1" cy="57.8" r="0.5" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="164.4" cy="70.9" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="952.6" cy="78.6" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="313.4" cy="56.8" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="384.0" cy="42.5" r="0.6" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="14.9" cy="62.8" r="0.5" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="585.1" cy="50.0" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="948.5" cy="67.8" r="1.4" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="329.6" cy="68.5" r="1.4" fill="#e6e9f2" opacity="0.47"/>
<circle class="t2" cx="52.9" cy="59.2" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="729.2" cy="63.1" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="806.6" cy="52.4" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="707.0" cy="80.7" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="634.4" cy="54.1" r="1" fill="#e6e9f2" opacity="0.6"/>
<circle class="t2" cx="557.4" cy="45.4" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t0" cx="13.2" cy="44.9" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="100.1" cy="35.5" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="839.2" cy="56.0" r="0.6" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="646.9" cy="31.9" r="1" fill="#e6e9f2" opacity="0.62"/>
<circle class="t0" cx="291.6" cy="67.1" r="1.4" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="204.3" cy="49.1" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="140.8" cy="52.1" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="963.1" cy="68.5" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="289.8" cy="66.2" r="1" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="983.4" cy="47.6" r="1" fill="#e6e9f2" opacity="0.07"/>
<circle class="t2" cx="459.8" cy="56.1" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t0" cx="389.1" cy="90.0" r="1.4" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="742.5" cy="42.7" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="813.8" cy="28.7" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="889.8" cy="58.3" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t1" cx="13.5" cy="43.6" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t0" cx="378.6" cy="60.9" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="745.7" cy="64.0" r="0.5" fill="#e6e9f2" opacity="0.5"/>
<circle class="t1" cx="294.0" cy="53.6" r="0.5" fill="#e6e9f2" opacity="0.34"/>
<circle class="t1" cx="988.8" cy="48.0" r="0.8" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="285.0" cy="52.5" r="0.8" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="155.9" cy="75.8" r="0.6" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="779.4" cy="57.1" r="0.5" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="628.3" cy="90.5" r="0.6" fill="#e6e9f2" opacity="0.55"/>
<circle class="t2" cx="58.5" cy="41.5" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="747.6" cy="52.4" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="472.7" cy="50.3" r="0.8" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="734.3" cy="71.5" r="0.6" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="556.2" cy="58.3" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="168.4" cy="68.5" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="898.1" cy="91.5" r="1" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="198.6" cy="71.6" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="263.2" cy="67.4" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t2" cx="744.7" cy="46.8" r="0.6" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="341.4" cy="68.1" r="1" fill="#e6e9f2" opacity="0.32"/>
<circle class="t2" cx="958.3" cy="72.5" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="888.9" cy="72.6" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="433.2" cy="49.5" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="705.3" cy="85.5" r="1.4" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="81.7" cy="91.2" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="253.5" cy="45.4" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="521.9" cy="45.2" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="771.3" cy="27.5" r="0.6" fill="#e6e9f2" opacity="0.23"/>
<circle class="t0" cx="911.5" cy="52.2" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="438.7" cy="49.9" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="523.9" cy="47.1" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="536.7" cy="52.6" r="0.8" fill="#e6e9f2" opacity="0.78"/>
<circle class="t0" cx="641.7" cy="72.7" r="1.4" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="951.4" cy="48.6" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="200.2" cy="76.2" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="425.8" cy="45.7" r="0.6" fill="#e6e9f2" opacity="0.49"/>
<circle class="t1" cx="691.9" cy="57.2" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="296.3" cy="46.1" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="960.5" cy="49.5" r="1" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="755.3" cy="85.7" r="0.5" fill="#e6e9f2" opacity="0.51"/>
<circle class="t1" cx="495.8" cy="64.1" r="0.5" fill="#e6e9f2" opacity="0.81"/>
<circle class="t1" cx="153.5" cy="69.8" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="964.6" cy="63.1" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="890.2" cy="63.8" r="0.5" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="923.0" cy="55.4" r="1" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="661.1" cy="68.4" r="0.8" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="443.6" cy="64.7" r="0.8" fill="#e6e9f2" opacity="0.46"/>
<circle class="t2" cx="877.5" cy="63.8" r="0.6" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="763.4" cy="50.2" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="201.8" cy="85.3" r="1" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="367.0" cy="63.0" r="0.6" fill="#e6e9f2" opacity="0.59"/>
<circle class="t0" cx="761.3" cy="57.8" r="1" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="71.3" cy="70.1" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="342.3" cy="54.4" r="0.8" fill="#e6e9f2" opacity="0.63"/>
<circle class="t1" cx="614.6" cy="58.2" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="717.1" cy="83.8" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="239.2" cy="22.9" r="0.8" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="808.5" cy="65.8" r="1" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="796.5" cy="58.0" r="1.4" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="854.0" cy="32.2" r="0.8" fill="#e6e9f2" opacity="0.34"/>
<circle class="t0" cx="593.8" cy="45.1" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="646.6" cy="58.9" r="1.4" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="167.5" cy="53.7" r="0.8" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="214.2" cy="63.1" r="1" fill="#e6e9f2" opacity="0.48"/>
<circle class="t1" cx="962.7" cy="63.7" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="240.2" cy="67.1" r="0.5" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="298.0" cy="57.8" r="0.8" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="252.5" cy="71.6" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="876.5" cy="48.2" r="0.8" fill="#e6e9f2" opacity="0.37"/>
<circle class="t0" cx="507.2" cy="53.7" r="0.5" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="981.1" cy="73.6" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="49.6" cy="70.2" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t0" cx="195.8" cy="79.6" r="0.8" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="184.2" cy="56.6" r="0.8" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="661.5" cy="81.4" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="46.7" cy="60.9" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="989.9" cy="83.7" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="410.8" cy="65.8" r="0.6" fill="#e6e9f2" opacity="0.54"/>
<circle class="t1" cx="86.4" cy="77.2" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t2" cx="789.9" cy="63.4" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="533.3" cy="51.4" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t1" cx="664.5" cy="47.6" r="0.5" fill="#e6e9f2" opacity="0.33"/>
<circle class="t1" cx="565.2" cy="50.3" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="406.9" cy="72.2" r="1" fill="#e6e9f2" opacity="0.68"/>
<circle class="t1" cx="425.3" cy="66.6" r="1" fill="#e6e9f2" opacity="0.63"/>
<circle class="t0" cx="137.4" cy="46.2" r="1.4" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="800.3" cy="44.4" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="351.0" cy="71.8" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="75.8" cy="41.3" r="0.8" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="934.2" cy="76.8" r="0.8" fill="#e6e9f2" opacity="0.1"/>
<circle class="t2" cx="917.6" cy="35.2" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="849.5" cy="81.0" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="202.2" cy="40.9" r="1" fill="#e6e9f2" opacity="0.45"/>
<circle class="t1" cx="163.3" cy="63.3" r="0.5" fill="#e6e9f2" opacity="0.17"/>
<circle class="t2" cx="961.3" cy="63.9" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="327.7" cy="51.0" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="842.0" cy="63.8" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="391.4" cy="38.6" r="1" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="185.2" cy="103.9" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="616.2" cy="61.0" r="0.6" fill="#e6e9f2" opacity="0.61"/>
<circle class="t1" cx="402.3" cy="72.9" r="0.5" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="504.3" cy="65.8" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="137.7" cy="71.5" r="1.4" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="747.0" cy="53.9" r="0.6" fill="#e6e9f2" opacity="0.17"/>
<circle class="t0" cx="75.1" cy="42.6" r="0.6" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="878.0" cy="44.9" r="0.6" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="716.7" cy="65.1" r="0.8" fill="#e6e9f2" opacity="0.23"/>
<circle class="t1" cx="888.6" cy="87.9" r="1" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="502.2" cy="69.0" r="1.4" fill="#e6e9f2" opacity="0.55"/>
<circle class="t0" cx="322.7" cy="55.1" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="168.0" cy="80.9" r="0.6" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="269.1" cy="51.2" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="362.6" cy="73.3" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="535.0" cy="46.3" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="980.7" cy="47.5" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t0" cx="613.1" cy="53.4" r="0.8" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="258.6" cy="32.3" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="742.2" cy="26.9" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="623.1" cy="47.6" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="610.3" cy="67.1" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="565.8" cy="54.0" r="0.6" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="305.1" cy="77.2" r="0.6" fill="#e6e9f2" opacity="0.33"/>
<circle class="t0" cx="821.9" cy="61.4" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="72.4" cy="62.1" r="0.8" fill="#e6e9f2" opacity="0.18"/>
<g class="glint"><ellipse cx="500" cy="60" rx="130" ry="9" fill="url(#g)" opacity="1"/></g>
</svg>
ASTROVA_EOF

cat > frontend/src/assets/galaxy-vertical-still.svg <<'ASTROVA_EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 1000" preserveAspectRatio="none">
<defs><radialGradient id="g"><stop offset="0" stop-color="#dfe3ee" stop-opacity=".55"/><stop offset="1" stop-color="#dfe3ee" stop-opacity="0"/></radialGradient></defs>
<style>.glint{opacity:0}</style>
<ellipse cx="60" cy="500" rx="46" ry="500" fill="url(#g)" opacity="0.3"/>
<ellipse cx="60" cy="500" rx="14" ry="470" fill="url(#g)" opacity="0.55"/>
<g class="core"><ellipse cx="60" cy="500" rx="2" ry="500" fill="url(#g)" opacity="0.9"/></g>
<g class="n"><ellipse cx="52.55985447741786" cy="175.0515778673325" rx="12.533658707664273" ry="39.050950435470114" fill="url(#g)" opacity="0.28"/></g>
<g class="n"><ellipse cx="58.29358442063037" cy="449.5707195834133" rx="8.811984946845895" ry="60.44614399136522" fill="url(#g)" opacity="0.16"/></g>
<g class="n"><ellipse cx="64.05107876715776" cy="748.407614750749" rx="8.977975930044664" ry="35.4427808006319" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="63.99054430529555" cy="421.4771607345929" rx="16.784065113678253" ry="86.86253654742035" fill="url(#g)" opacity="0.27"/></g>
<g class="n"><ellipse cx="62.46962519368705" cy="340.10305761207394" rx="21.66757147830088" ry="32.794960837065375" fill="url(#g)" opacity="0.32"/></g>
<g class="n"><ellipse cx="63.15323581487368" cy="562.0161243834743" rx="12.31874553742708" ry="78.96758154720189" fill="url(#g)" opacity="0.19"/></g>
<g class="n"><ellipse cx="65.0566299602572" cy="167.7196209797256" rx="16.94478856496658" ry="52.34385256354388" fill="url(#g)" opacity="0.26"/></g>
<g class="n"><ellipse cx="61.987418028557535" cy="565.0270162658055" rx="17.525599624545002" ry="55.65553834016417" fill="url(#g)" opacity="0.21"/></g>
<g class="n"><ellipse cx="60.3877948624477" cy="651.2357696344742" rx="14.344581269190854" ry="47.98601981182094" fill="url(#g)" opacity="0.31"/></g>
<g class="n"><ellipse cx="70.44994879845657" cy="338.8327013165417" rx="15.35275105336032" ry="82.50824973440574" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="65.354685518568" cy="695.4271064695895" rx="21.72244786489615" ry="37.083946695297726" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="67.56673433925931" cy="555.4997146108118" rx="8.548901598664127" ry="70.09295139206371" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="52.25908538231329" cy="571.721106599814" rx="20.256689365632436" ry="48.8248507708858" fill="url(#g)" opacity="0.29"/></g>
<g class="n"><ellipse cx="55.751031259073045" cy="624.7556761607526" rx="19.75954892717558" ry="86.68086570647625" fill="url(#g)" opacity="0.24"/></g>
<circle class="t2" cx="53.5" cy="69.5" r="1" fill="#e6e9f2" opacity="0.15"/>
<circle class="t2" cx="39.3" cy="388.1" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="63.7" cy="462.5" r="0.6" fill="#e6e9f2" opacity="0.67"/>
<circle class="t0" cx="66.5" cy="136.8" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="74.3" cy="864.0" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="67.9" cy="812.9" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t0" cx="54.0" cy="976.7" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="46.6" cy="158.3" r="0.6" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="65.0" cy="824.5" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t1" cx="71.1" cy="607.6" r="0.6" fill="#e6e9f2" opacity="0.56"/>
<circle class="t0" cx="43.3" cy="515.2" r="1" fill="#e6e9f2" opacity="0.77"/>
<circle class="t2" cx="44.8" cy="774.4" r="1.4" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="76.9" cy="401.0" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="72.9" cy="214.6" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="68.6" cy="61.5" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="60.0" cy="78.9" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="79.6" cy="631.7" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="54.4" cy="488.3" r="1" fill="#e6e9f2" opacity="0.53"/>
<circle class="t1" cx="71.0" cy="94.2" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="68.2" cy="168.2" r="0.6" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="71.4" cy="527.7" r="1.4" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="75.0" cy="640.1" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="53.4" cy="900.1" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="68.4" cy="228.6" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="62.6" cy="735.1" r="0.5" fill="#e6e9f2" opacity="0.55"/>
<circle class="t1" cx="77.9" cy="784.3" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="44.8" cy="603.0" r="0.8" fill="#e6e9f2" opacity="0.7"/>
<circle class="t0" cx="82.6" cy="367.3" r="0.5" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="65.9" cy="202.8" r="0.5" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="80.1" cy="649.9" r="0.5" fill="#e6e9f2" opacity="0.58"/>
<circle class="t0" cx="41.9" cy="127.5" r="1" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="75.2" cy="435.2" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="57.1" cy="937.2" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t0" cx="43.5" cy="176.6" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="62.9" cy="896.8" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="52.1" cy="353.4" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="81.4" cy="24.0" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t0" cx="56.0" cy="864.3" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="61.2" cy="297.1" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="79.9" cy="138.5" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="67.2" cy="659.2" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t0" cx="43.4" cy="523.0" r="1" fill="#e6e9f2" opacity="0.69"/>
<circle class="t0" cx="61.4" cy="606.4" r="1" fill="#e6e9f2" opacity="0.52"/>
<circle class="t0" cx="51.6" cy="127.9" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="34.2" cy="530.1" r="0.5" fill="#e6e9f2" opacity="0.38"/>
<circle class="t0" cx="62.9" cy="281.4" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="64.3" cy="37.3" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="56.6" cy="604.0" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="24.6" cy="532.6" r="1.4" fill="#e6e9f2" opacity="0.74"/>
<circle class="t1" cx="64.9" cy="933.3" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="45.3" cy="208.5" r="1" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="65.0" cy="667.7" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t2" cx="78.7" cy="306.7" r="0.8" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="78.1" cy="875.2" r="0.6" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="66.7" cy="102.2" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t2" cx="54.1" cy="432.9" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="50.0" cy="201.8" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t0" cx="81.8" cy="441.6" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="54.5" cy="621.4" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="59.6" cy="276.5" r="0.8" fill="#e6e9f2" opacity="0.47"/>
<circle class="t1" cx="73.2" cy="813.4" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="41.7" cy="910.8" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="81.4" cy="97.7" r="0.5" fill="#e6e9f2" opacity="0.16"/>
<circle class="t0" cx="68.1" cy="26.5" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t1" cx="87.3" cy="849.1" r="0.5" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="72.2" cy="552.0" r="1.4" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="60.5" cy="526.4" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="67.2" cy="207.7" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="38.9" cy="211.8" r="0.8" fill="#e6e9f2" opacity="0.42"/>
<circle class="t0" cx="67.5" cy="984.6" r="0.5" fill="#e6e9f2" opacity="0.07"/>
<circle class="t0" cx="77.9" cy="505.5" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="57.5" cy="812.5" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="72.6" cy="881.0" r="0.6" fill="#e6e9f2" opacity="0.2"/>
<circle class="t2" cx="57.6" cy="825.6" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="67.5" cy="350.6" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t2" cx="62.7" cy="64.3" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="57.8" cy="667.1" r="0.5" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="70.9" cy="164.4" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="78.6" cy="952.6" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="56.8" cy="313.4" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="42.5" cy="384.0" r="0.6" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="62.8" cy="14.9" r="0.5" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="50.0" cy="585.1" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="67.8" cy="948.5" r="1.4" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="68.5" cy="329.6" r="1.4" fill="#e6e9f2" opacity="0.47"/>
<circle class="t2" cx="59.2" cy="52.9" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="63.1" cy="729.2" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="52.4" cy="806.6" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="80.7" cy="707.0" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="54.1" cy="634.4" r="1" fill="#e6e9f2" opacity="0.6"/>
<circle class="t2" cx="45.4" cy="557.4" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t0" cx="44.9" cy="13.2" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="35.5" cy="100.1" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="56.0" cy="839.2" r="0.6" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="31.9" cy="646.9" r="1" fill="#e6e9f2" opacity="0.62"/>
<circle class="t0" cx="67.1" cy="291.6" r="1.4" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="49.1" cy="204.3" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="52.1" cy="140.8" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="68.5" cy="963.1" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="66.2" cy="289.8" r="1" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="47.6" cy="983.4" r="1" fill="#e6e9f2" opacity="0.07"/>
<circle class="t2" cx="56.1" cy="459.8" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t0" cx="90.0" cy="389.1" r="1.4" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="42.7" cy="742.5" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="28.7" cy="813.8" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="58.3" cy="889.8" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t1" cx="43.6" cy="13.5" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t0" cx="60.9" cy="378.6" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="64.0" cy="745.7" r="0.5" fill="#e6e9f2" opacity="0.5"/>
<circle class="t1" cx="53.6" cy="294.0" r="0.5" fill="#e6e9f2" opacity="0.34"/>
<circle class="t1" cx="48.0" cy="988.8" r="0.8" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="52.5" cy="285.0" r="0.8" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="75.8" cy="155.9" r="0.6" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="57.1" cy="779.4" r="0.5" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="90.5" cy="628.3" r="0.6" fill="#e6e9f2" opacity="0.55"/>
<circle class="t2" cx="41.5" cy="58.5" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="52.4" cy="747.6" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="50.3" cy="472.7" r="0.8" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="71.5" cy="734.3" r="0.6" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="58.3" cy="556.2" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="68.5" cy="168.4" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="91.5" cy="898.1" r="1" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="71.6" cy="198.6" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="67.4" cy="263.2" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t2" cx="46.8" cy="744.7" r="0.6" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="68.1" cy="341.4" r="1" fill="#e6e9f2" opacity="0.32"/>
<circle class="t2" cx="72.5" cy="958.3" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="72.6" cy="888.9" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="49.5" cy="433.2" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="85.5" cy="705.3" r="1.4" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="91.2" cy="81.7" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="45.4" cy="253.5" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="45.2" cy="521.9" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="27.5" cy="771.3" r="0.6" fill="#e6e9f2" opacity="0.23"/>
<circle class="t0" cx="52.2" cy="911.5" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="49.9" cy="438.7" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="47.1" cy="523.9" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="52.6" cy="536.7" r="0.8" fill="#e6e9f2" opacity="0.78"/>
<circle class="t0" cx="72.7" cy="641.7" r="1.4" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="48.6" cy="951.4" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="76.2" cy="200.2" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="45.7" cy="425.8" r="0.6" fill="#e6e9f2" opacity="0.49"/>
<circle class="t1" cx="57.2" cy="691.9" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="46.1" cy="296.3" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="49.5" cy="960.5" r="1" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="85.7" cy="755.3" r="0.5" fill="#e6e9f2" opacity="0.51"/>
<circle class="t1" cx="64.1" cy="495.8" r="0.5" fill="#e6e9f2" opacity="0.81"/>
<circle class="t1" cx="69.8" cy="153.5" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="63.1" cy="964.6" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="63.8" cy="890.2" r="0.5" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="55.4" cy="923.0" r="1" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="68.4" cy="661.1" r="0.8" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="64.7" cy="443.6" r="0.8" fill="#e6e9f2" opacity="0.46"/>
<circle class="t2" cx="63.8" cy="877.5" r="0.6" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="50.2" cy="763.4" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="85.3" cy="201.8" r="1" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="63.0" cy="367.0" r="0.6" fill="#e6e9f2" opacity="0.59"/>
<circle class="t0" cx="57.8" cy="761.3" r="1" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="70.1" cy="71.3" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="54.4" cy="342.3" r="0.8" fill="#e6e9f2" opacity="0.63"/>
<circle class="t1" cx="58.2" cy="614.6" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="83.8" cy="717.1" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="22.9" cy="239.2" r="0.8" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="65.8" cy="808.5" r="1" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="58.0" cy="796.5" r="1.4" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="32.2" cy="854.0" r="0.8" fill="#e6e9f2" opacity="0.34"/>
<circle class="t0" cx="45.1" cy="593.8" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="58.9" cy="646.6" r="1.4" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="53.7" cy="167.5" r="0.8" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="63.1" cy="214.2" r="1" fill="#e6e9f2" opacity="0.48"/>
<circle class="t1" cx="63.7" cy="962.7" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="67.1" cy="240.2" r="0.5" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="57.8" cy="298.0" r="0.8" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="71.6" cy="252.5" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="48.2" cy="876.5" r="0.8" fill="#e6e9f2" opacity="0.37"/>
<circle class="t0" cx="53.7" cy="507.2" r="0.5" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="73.6" cy="981.1" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="70.2" cy="49.6" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t0" cx="79.6" cy="195.8" r="0.8" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="56.6" cy="184.2" r="0.8" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="81.4" cy="661.5" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="60.9" cy="46.7" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="83.7" cy="989.9" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="65.8" cy="410.8" r="0.6" fill="#e6e9f2" opacity="0.54"/>
<circle class="t1" cx="77.2" cy="86.4" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t2" cx="63.4" cy="789.9" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="51.4" cy="533.3" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t1" cx="47.6" cy="664.5" r="0.5" fill="#e6e9f2" opacity="0.33"/>
<circle class="t1" cx="50.3" cy="565.2" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="72.2" cy="406.9" r="1" fill="#e6e9f2" opacity="0.68"/>
<circle class="t1" cx="66.6" cy="425.3" r="1" fill="#e6e9f2" opacity="0.63"/>
<circle class="t0" cx="46.2" cy="137.4" r="1.4" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="44.4" cy="800.3" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="71.8" cy="351.0" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="41.3" cy="75.8" r="0.8" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="76.8" cy="934.2" r="0.8" fill="#e6e9f2" opacity="0.1"/>
<circle class="t2" cx="35.2" cy="917.6" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="81.0" cy="849.5" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="40.9" cy="202.2" r="1" fill="#e6e9f2" opacity="0.45"/>
<circle class="t1" cx="63.3" cy="163.3" r="0.5" fill="#e6e9f2" opacity="0.17"/>
<circle class="t2" cx="63.9" cy="961.3" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="51.0" cy="327.7" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="63.8" cy="842.0" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="38.6" cy="391.4" r="1" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="103.9" cy="185.2" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="61.0" cy="616.2" r="0.6" fill="#e6e9f2" opacity="0.61"/>
<circle class="t1" cx="72.9" cy="402.3" r="0.5" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="65.8" cy="504.3" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="71.5" cy="137.7" r="1.4" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="53.9" cy="747.0" r="0.6" fill="#e6e9f2" opacity="0.17"/>
<circle class="t0" cx="42.6" cy="75.1" r="0.6" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="44.9" cy="878.0" r="0.6" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="65.1" cy="716.7" r="0.8" fill="#e6e9f2" opacity="0.23"/>
<circle class="t1" cx="87.9" cy="888.6" r="1" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="69.0" cy="502.2" r="1.4" fill="#e6e9f2" opacity="0.55"/>
<circle class="t0" cx="55.1" cy="322.7" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="80.9" cy="168.0" r="0.6" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="51.2" cy="269.1" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="73.3" cy="362.6" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="46.3" cy="535.0" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="47.5" cy="980.7" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t0" cx="53.4" cy="613.1" r="0.8" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="32.3" cy="258.6" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="26.9" cy="742.2" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="47.6" cy="623.1" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="67.1" cy="610.3" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="54.0" cy="565.8" r="0.6" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="77.2" cy="305.1" r="0.6" fill="#e6e9f2" opacity="0.33"/>
<circle class="t0" cx="61.4" cy="821.9" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="62.1" cy="72.4" r="0.8" fill="#e6e9f2" opacity="0.18"/>
<g class="glint"><ellipse cx="60" cy="500" rx="9" ry="130" fill="url(#g)" opacity="1"/></g>
</svg>
ASTROVA_EOF

cat > frontend/src/assets/galaxy-vertical.svg <<'ASTROVA_EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 1000" preserveAspectRatio="none">
<defs><radialGradient id="g"><stop offset="0" stop-color="#dfe3ee" stop-opacity=".55"/><stop offset="1" stop-color="#dfe3ee" stop-opacity="0"/></radialGradient></defs>
<style>@media (prefers-reduced-motion: no-preference){.t0,.t1,.t2{animation:tw 3.2s ease-in-out infinite}.t1{animation-delay:-1.1s;animation-duration:4.1s}.t2{animation-delay:-2.3s;animation-duration:2.6s}.n{animation:dr 7s ease-in-out infinite alternate}.core{animation:br 5s ease-in-out infinite alternate}.glint{animation:gl 6s linear infinite}}.glint{opacity:0}@keyframes tw{50%{opacity:.05}}@keyframes br{from{opacity:.45}to{opacity:1}}@keyframes dr{from{transform:translate(0px,-45px)}to{transform:translate(0px,45px)}}@keyframes gl{0%{opacity:0;transform:translate(0px,-430px)}15%,80%{opacity:1}100%{opacity:0;transform:translate(0px,430px)}}</style>
<ellipse cx="60" cy="500" rx="46" ry="500" fill="url(#g)" opacity="0.3"/>
<ellipse cx="60" cy="500" rx="14" ry="470" fill="url(#g)" opacity="0.55"/>
<g class="core"><ellipse cx="60" cy="500" rx="2" ry="500" fill="url(#g)" opacity="0.9"/></g>
<g class="n"><ellipse cx="52.55985447741786" cy="175.0515778673325" rx="12.533658707664273" ry="39.050950435470114" fill="url(#g)" opacity="0.28"/></g>
<g class="n"><ellipse cx="58.29358442063037" cy="449.5707195834133" rx="8.811984946845895" ry="60.44614399136522" fill="url(#g)" opacity="0.16"/></g>
<g class="n"><ellipse cx="64.05107876715776" cy="748.407614750749" rx="8.977975930044664" ry="35.4427808006319" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="63.99054430529555" cy="421.4771607345929" rx="16.784065113678253" ry="86.86253654742035" fill="url(#g)" opacity="0.27"/></g>
<g class="n"><ellipse cx="62.46962519368705" cy="340.10305761207394" rx="21.66757147830088" ry="32.794960837065375" fill="url(#g)" opacity="0.32"/></g>
<g class="n"><ellipse cx="63.15323581487368" cy="562.0161243834743" rx="12.31874553742708" ry="78.96758154720189" fill="url(#g)" opacity="0.19"/></g>
<g class="n"><ellipse cx="65.0566299602572" cy="167.7196209797256" rx="16.94478856496658" ry="52.34385256354388" fill="url(#g)" opacity="0.26"/></g>
<g class="n"><ellipse cx="61.987418028557535" cy="565.0270162658055" rx="17.525599624545002" ry="55.65553834016417" fill="url(#g)" opacity="0.21"/></g>
<g class="n"><ellipse cx="60.3877948624477" cy="651.2357696344742" rx="14.344581269190854" ry="47.98601981182094" fill="url(#g)" opacity="0.31"/></g>
<g class="n"><ellipse cx="70.44994879845657" cy="338.8327013165417" rx="15.35275105336032" ry="82.50824973440574" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="65.354685518568" cy="695.4271064695895" rx="21.72244786489615" ry="37.083946695297726" fill="url(#g)" opacity="0.23"/></g>
<g class="n"><ellipse cx="67.56673433925931" cy="555.4997146108118" rx="8.548901598664127" ry="70.09295139206371" fill="url(#g)" opacity="0.3"/></g>
<g class="n"><ellipse cx="52.25908538231329" cy="571.721106599814" rx="20.256689365632436" ry="48.8248507708858" fill="url(#g)" opacity="0.29"/></g>
<g class="n"><ellipse cx="55.751031259073045" cy="624.7556761607526" rx="19.75954892717558" ry="86.68086570647625" fill="url(#g)" opacity="0.24"/></g>
<circle class="t2" cx="53.5" cy="69.5" r="1" fill="#e6e9f2" opacity="0.15"/>
<circle class="t2" cx="39.3" cy="388.1" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="63.7" cy="462.5" r="0.6" fill="#e6e9f2" opacity="0.67"/>
<circle class="t0" cx="66.5" cy="136.8" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="74.3" cy="864.0" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="67.9" cy="812.9" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t0" cx="54.0" cy="976.7" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="46.6" cy="158.3" r="0.6" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="65.0" cy="824.5" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t1" cx="71.1" cy="607.6" r="0.6" fill="#e6e9f2" opacity="0.56"/>
<circle class="t0" cx="43.3" cy="515.2" r="1" fill="#e6e9f2" opacity="0.77"/>
<circle class="t2" cx="44.8" cy="774.4" r="1.4" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="76.9" cy="401.0" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="72.9" cy="214.6" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="68.6" cy="61.5" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="60.0" cy="78.9" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="79.6" cy="631.7" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="54.4" cy="488.3" r="1" fill="#e6e9f2" opacity="0.53"/>
<circle class="t1" cx="71.0" cy="94.2" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="68.2" cy="168.2" r="0.6" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="71.4" cy="527.7" r="1.4" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="75.0" cy="640.1" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="53.4" cy="900.1" r="1.4" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="68.4" cy="228.6" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="62.6" cy="735.1" r="0.5" fill="#e6e9f2" opacity="0.55"/>
<circle class="t1" cx="77.9" cy="784.3" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="44.8" cy="603.0" r="0.8" fill="#e6e9f2" opacity="0.7"/>
<circle class="t0" cx="82.6" cy="367.3" r="0.5" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="65.9" cy="202.8" r="0.5" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="80.1" cy="649.9" r="0.5" fill="#e6e9f2" opacity="0.58"/>
<circle class="t0" cx="41.9" cy="127.5" r="1" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="75.2" cy="435.2" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="57.1" cy="937.2" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t0" cx="43.5" cy="176.6" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="62.9" cy="896.8" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="52.1" cy="353.4" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t2" cx="81.4" cy="24.0" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t0" cx="56.0" cy="864.3" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="61.2" cy="297.1" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="79.9" cy="138.5" r="0.8" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="67.2" cy="659.2" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t0" cx="43.4" cy="523.0" r="1" fill="#e6e9f2" opacity="0.69"/>
<circle class="t0" cx="61.4" cy="606.4" r="1" fill="#e6e9f2" opacity="0.52"/>
<circle class="t0" cx="51.6" cy="127.9" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="34.2" cy="530.1" r="0.5" fill="#e6e9f2" opacity="0.38"/>
<circle class="t0" cx="62.9" cy="281.4" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="64.3" cy="37.3" r="1.4" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="56.6" cy="604.0" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t2" cx="24.6" cy="532.6" r="1.4" fill="#e6e9f2" opacity="0.74"/>
<circle class="t1" cx="64.9" cy="933.3" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="45.3" cy="208.5" r="1" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="65.0" cy="667.7" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t2" cx="78.7" cy="306.7" r="0.8" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="78.1" cy="875.2" r="0.6" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="66.7" cy="102.2" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t2" cx="54.1" cy="432.9" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="50.0" cy="201.8" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t0" cx="81.8" cy="441.6" r="1" fill="#e6e9f2" opacity="0.41"/>
<circle class="t0" cx="54.5" cy="621.4" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="59.6" cy="276.5" r="0.8" fill="#e6e9f2" opacity="0.47"/>
<circle class="t1" cx="73.2" cy="813.4" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="41.7" cy="910.8" r="1" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="81.4" cy="97.7" r="0.5" fill="#e6e9f2" opacity="0.16"/>
<circle class="t0" cx="68.1" cy="26.5" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t1" cx="87.3" cy="849.1" r="0.5" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="72.2" cy="552.0" r="1.4" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="60.5" cy="526.4" r="0.8" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="67.2" cy="207.7" r="0.8" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="38.9" cy="211.8" r="0.8" fill="#e6e9f2" opacity="0.42"/>
<circle class="t0" cx="67.5" cy="984.6" r="0.5" fill="#e6e9f2" opacity="0.07"/>
<circle class="t0" cx="77.9" cy="505.5" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="57.5" cy="812.5" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="72.6" cy="881.0" r="0.6" fill="#e6e9f2" opacity="0.2"/>
<circle class="t2" cx="57.6" cy="825.6" r="0.6" fill="#e6e9f2" opacity="0.25"/>
<circle class="t0" cx="67.5" cy="350.6" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t2" cx="62.7" cy="64.3" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="57.8" cy="667.1" r="0.5" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="70.9" cy="164.4" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="78.6" cy="952.6" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="56.8" cy="313.4" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="42.5" cy="384.0" r="0.6" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="62.8" cy="14.9" r="0.5" fill="#e6e9f2" opacity="0.09"/>
<circle class="t2" cx="50.0" cy="585.1" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="67.8" cy="948.5" r="1.4" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="68.5" cy="329.6" r="1.4" fill="#e6e9f2" opacity="0.47"/>
<circle class="t2" cx="59.2" cy="52.9" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="63.1" cy="729.2" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="52.4" cy="806.6" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="80.7" cy="707.0" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="54.1" cy="634.4" r="1" fill="#e6e9f2" opacity="0.6"/>
<circle class="t2" cx="45.4" cy="557.4" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t0" cx="44.9" cy="13.2" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="35.5" cy="100.1" r="0.8" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="56.0" cy="839.2" r="0.6" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="31.9" cy="646.9" r="1" fill="#e6e9f2" opacity="0.62"/>
<circle class="t0" cx="67.1" cy="291.6" r="1.4" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="49.1" cy="204.3" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="52.1" cy="140.8" r="0.5" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="68.5" cy="963.1" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="66.2" cy="289.8" r="1" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="47.6" cy="983.4" r="1" fill="#e6e9f2" opacity="0.07"/>
<circle class="t2" cx="56.1" cy="459.8" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t0" cx="90.0" cy="389.1" r="1.4" fill="#e6e9f2" opacity="0.25"/>
<circle class="t1" cx="42.7" cy="742.5" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t2" cx="28.7" cy="813.8" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="58.3" cy="889.8" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t1" cx="43.6" cy="13.5" r="0.6" fill="#e6e9f2" opacity="0.14"/>
<circle class="t0" cx="60.9" cy="378.6" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="64.0" cy="745.7" r="0.5" fill="#e6e9f2" opacity="0.5"/>
<circle class="t1" cx="53.6" cy="294.0" r="0.5" fill="#e6e9f2" opacity="0.34"/>
<circle class="t1" cx="48.0" cy="988.8" r="0.8" fill="#e6e9f2" opacity="0.2"/>
<circle class="t0" cx="52.5" cy="285.0" r="0.8" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="75.8" cy="155.9" r="0.6" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="57.1" cy="779.4" r="0.5" fill="#e6e9f2" opacity="0.43"/>
<circle class="t2" cx="90.5" cy="628.3" r="0.6" fill="#e6e9f2" opacity="0.55"/>
<circle class="t2" cx="41.5" cy="58.5" r="1" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="52.4" cy="747.6" r="1.4" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="50.3" cy="472.7" r="0.8" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="71.5" cy="734.3" r="0.6" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="58.3" cy="556.2" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="68.5" cy="168.4" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="91.5" cy="898.1" r="1" fill="#e6e9f2" opacity="0.13"/>
<circle class="t0" cx="71.6" cy="198.6" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="67.4" cy="263.2" r="0.6" fill="#e6e9f2" opacity="0.5"/>
<circle class="t2" cx="46.8" cy="744.7" r="0.6" fill="#e6e9f2" opacity="0.3"/>
<circle class="t0" cx="68.1" cy="341.4" r="1" fill="#e6e9f2" opacity="0.32"/>
<circle class="t2" cx="72.5" cy="958.3" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="72.6" cy="888.9" r="1" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="49.5" cy="433.2" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="85.5" cy="705.3" r="1.4" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="91.2" cy="81.7" r="1" fill="#e6e9f2" opacity="0.31"/>
<circle class="t0" cx="45.4" cy="253.5" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t2" cx="45.2" cy="521.9" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="27.5" cy="771.3" r="0.6" fill="#e6e9f2" opacity="0.23"/>
<circle class="t0" cx="52.2" cy="911.5" r="0.8" fill="#e6e9f2" opacity="0.22"/>
<circle class="t0" cx="49.9" cy="438.7" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="47.1" cy="523.9" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t1" cx="52.6" cy="536.7" r="0.8" fill="#e6e9f2" opacity="0.78"/>
<circle class="t0" cx="72.7" cy="641.7" r="1.4" fill="#e6e9f2" opacity="0.31"/>
<circle class="t2" cx="48.6" cy="951.4" r="0.8" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="76.2" cy="200.2" r="0.8" fill="#e6e9f2" opacity="0.21"/>
<circle class="t1" cx="45.7" cy="425.8" r="0.6" fill="#e6e9f2" opacity="0.49"/>
<circle class="t1" cx="57.2" cy="691.9" r="0.6" fill="#e6e9f2" opacity="0.18"/>
<circle class="t2" cx="46.1" cy="296.3" r="0.5" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="49.5" cy="960.5" r="1" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="85.7" cy="755.3" r="0.5" fill="#e6e9f2" opacity="0.51"/>
<circle class="t1" cx="64.1" cy="495.8" r="0.5" fill="#e6e9f2" opacity="0.81"/>
<circle class="t1" cx="69.8" cy="153.5" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t0" cx="63.1" cy="964.6" r="0.6" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="63.8" cy="890.2" r="0.5" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="55.4" cy="923.0" r="1" fill="#e6e9f2" opacity="0.1"/>
<circle class="t1" cx="68.4" cy="661.1" r="0.8" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="64.7" cy="443.6" r="0.8" fill="#e6e9f2" opacity="0.46"/>
<circle class="t2" cx="63.8" cy="877.5" r="0.6" fill="#e6e9f2" opacity="0.21"/>
<circle class="t0" cx="50.2" cy="763.4" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="85.3" cy="201.8" r="1" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="63.0" cy="367.0" r="0.6" fill="#e6e9f2" opacity="0.59"/>
<circle class="t0" cx="57.8" cy="761.3" r="1" fill="#e6e9f2" opacity="0.16"/>
<circle class="t2" cx="70.1" cy="71.3" r="0.5" fill="#e6e9f2" opacity="0.28"/>
<circle class="t1" cx="54.4" cy="342.3" r="0.8" fill="#e6e9f2" opacity="0.63"/>
<circle class="t1" cx="58.2" cy="614.6" r="0.8" fill="#e6e9f2" opacity="0.35"/>
<circle class="t2" cx="83.8" cy="717.1" r="0.5" fill="#e6e9f2" opacity="0.18"/>
<circle class="t1" cx="22.9" cy="239.2" r="0.8" fill="#e6e9f2" opacity="0.49"/>
<circle class="t0" cx="65.8" cy="808.5" r="1" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="58.0" cy="796.5" r="1.4" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="32.2" cy="854.0" r="0.8" fill="#e6e9f2" opacity="0.34"/>
<circle class="t0" cx="45.1" cy="593.8" r="0.6" fill="#e6e9f2" opacity="0.43"/>
<circle class="t1" cx="58.9" cy="646.6" r="1.4" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="53.7" cy="167.5" r="0.8" fill="#e6e9f2" opacity="0.31"/>
<circle class="t1" cx="63.1" cy="214.2" r="1" fill="#e6e9f2" opacity="0.48"/>
<circle class="t1" cx="63.7" cy="962.7" r="1.4" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="67.1" cy="240.2" r="0.5" fill="#e6e9f2" opacity="0.44"/>
<circle class="t1" cx="57.8" cy="298.0" r="0.8" fill="#e6e9f2" opacity="0.26"/>
<circle class="t0" cx="71.6" cy="252.5" r="0.6" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="48.2" cy="876.5" r="0.8" fill="#e6e9f2" opacity="0.37"/>
<circle class="t0" cx="53.7" cy="507.2" r="0.5" fill="#e6e9f2" opacity="0.64"/>
<circle class="t0" cx="73.6" cy="981.1" r="1" fill="#e6e9f2" opacity="0.22"/>
<circle class="t1" cx="70.2" cy="49.6" r="0.6" fill="#e6e9f2" opacity="0.1"/>
<circle class="t0" cx="79.6" cy="195.8" r="0.8" fill="#e6e9f2" opacity="0.3"/>
<circle class="t2" cx="56.6" cy="184.2" r="0.8" fill="#e6e9f2" opacity="0.38"/>
<circle class="t2" cx="81.4" cy="661.5" r="1.4" fill="#e6e9f2" opacity="0.35"/>
<circle class="t1" cx="60.9" cy="46.7" r="0.6" fill="#e6e9f2" opacity="0.09"/>
<circle class="t0" cx="83.7" cy="989.9" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="65.8" cy="410.8" r="0.6" fill="#e6e9f2" opacity="0.54"/>
<circle class="t1" cx="77.2" cy="86.4" r="0.5" fill="#e6e9f2" opacity="0.19"/>
<circle class="t2" cx="63.4" cy="789.9" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="51.4" cy="533.3" r="1" fill="#e6e9f2" opacity="0.8"/>
<circle class="t1" cx="47.6" cy="664.5" r="0.5" fill="#e6e9f2" opacity="0.33"/>
<circle class="t1" cx="50.3" cy="565.2" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="72.2" cy="406.9" r="1" fill="#e6e9f2" opacity="0.68"/>
<circle class="t1" cx="66.6" cy="425.3" r="1" fill="#e6e9f2" opacity="0.63"/>
<circle class="t0" cx="46.2" cy="137.4" r="1.4" fill="#e6e9f2" opacity="0.15"/>
<circle class="t1" cx="44.4" cy="800.3" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t0" cx="71.8" cy="351.0" r="1.4" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="41.3" cy="75.8" r="0.8" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="76.8" cy="934.2" r="0.8" fill="#e6e9f2" opacity="0.1"/>
<circle class="t2" cx="35.2" cy="917.6" r="0.6" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="81.0" cy="849.5" r="1" fill="#e6e9f2" opacity="0.29"/>
<circle class="t0" cx="40.9" cy="202.2" r="1" fill="#e6e9f2" opacity="0.45"/>
<circle class="t1" cx="63.3" cy="163.3" r="0.5" fill="#e6e9f2" opacity="0.17"/>
<circle class="t2" cx="63.9" cy="961.3" r="0.5" fill="#e6e9f2" opacity="0.2"/>
<circle class="t1" cx="51.0" cy="327.7" r="1.4" fill="#e6e9f2" opacity="0.39"/>
<circle class="t1" cx="63.8" cy="842.0" r="1.4" fill="#e6e9f2" opacity="0.19"/>
<circle class="t1" cx="38.6" cy="391.4" r="1" fill="#e6e9f2" opacity="0.46"/>
<circle class="t1" cx="103.9" cy="185.2" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t1" cx="61.0" cy="616.2" r="0.6" fill="#e6e9f2" opacity="0.61"/>
<circle class="t1" cx="72.9" cy="402.3" r="0.5" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="65.8" cy="504.3" r="0.5" fill="#e6e9f2" opacity="0.27"/>
<circle class="t2" cx="71.5" cy="137.7" r="1.4" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="53.9" cy="747.0" r="0.6" fill="#e6e9f2" opacity="0.17"/>
<circle class="t0" cx="42.6" cy="75.1" r="0.6" fill="#e6e9f2" opacity="0.12"/>
<circle class="t1" cx="44.9" cy="878.0" r="0.6" fill="#e6e9f2" opacity="0.29"/>
<circle class="t2" cx="65.1" cy="716.7" r="0.8" fill="#e6e9f2" opacity="0.23"/>
<circle class="t1" cx="87.9" cy="888.6" r="1" fill="#e6e9f2" opacity="0.14"/>
<circle class="t1" cx="69.0" cy="502.2" r="1.4" fill="#e6e9f2" opacity="0.55"/>
<circle class="t0" cx="55.1" cy="322.7" r="0.6" fill="#e6e9f2" opacity="0.26"/>
<circle class="t1" cx="80.9" cy="168.0" r="0.6" fill="#e6e9f2" opacity="0.36"/>
<circle class="t2" cx="51.2" cy="269.1" r="0.5" fill="#e6e9f2" opacity="0.41"/>
<circle class="t2" cx="73.3" cy="362.6" r="0.5" fill="#e6e9f2" opacity="0.32"/>
<circle class="t1" cx="46.3" cy="535.0" r="0.8" fill="#e6e9f2" opacity="0.39"/>
<circle class="t0" cx="47.5" cy="980.7" r="1" fill="#e6e9f2" opacity="0.11"/>
<circle class="t0" cx="53.4" cy="613.1" r="0.8" fill="#e6e9f2" opacity="0.62"/>
<circle class="t2" cx="32.3" cy="258.6" r="0.8" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="26.9" cy="742.2" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="47.6" cy="623.1" r="0.6" fill="#e6e9f2" opacity="0.44"/>
<circle class="t0" cx="67.1" cy="610.3" r="0.5" fill="#e6e9f2" opacity="0.24"/>
<circle class="t2" cx="54.0" cy="565.8" r="0.6" fill="#e6e9f2" opacity="0.45"/>
<circle class="t0" cx="77.2" cy="305.1" r="0.6" fill="#e6e9f2" opacity="0.33"/>
<circle class="t0" cx="61.4" cy="821.9" r="0.6" fill="#e6e9f2" opacity="0.27"/>
<circle class="t0" cx="62.1" cy="72.4" r="0.8" fill="#e6e9f2" opacity="0.18"/>
<g class="glint"><ellipse cx="60" cy="500" rx="9" ry="130" fill="url(#g)" opacity="1"/></g>
</svg>
ASTROVA_EOF
rm -f frontend/src/assets/hero/README.md

base64 --decode > frontend/src/assets/mockup-galaxy-tee.webp <<'ASTROVA_EOF'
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
5ZjhAKj2NSsrnpg7jM3x0AAAAAAA
ASTROVA_EOF

base64 --decode > frontend/src/assets/mockup-hat.webp <<'ASTROVA_EOF'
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
AAAA
ASTROVA_EOF

base64 --decode > frontend/src/assets/mockup-soul-tee.webp <<'ASTROVA_EOF'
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
wiB9Wa5MdDlycs8zLJotxgbCgsKD3AAAAA==
ASTROVA_EOF
rm -f frontend/src/assets/shirt-front-back.webp
rm -f frontend/src/assets/wordmark.svg

base64 --decode > frontend/src/assets/wordmark.webp <<'ASTROVA_EOF'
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
AA==
ASTROVA_EOF

cat > frontend/src/cart.ts <<'ASTROVA_EOF'
// The shopping bag lives on the visitor's device. It only remembers WHICH items and
// how many; names and prices are always read fresh from the catalog.
import { useSyncExternalStore } from "react";

export interface BagLine {
  productId: string;
  size: string;
  color: string;
  quantity: number;
}

const KEY = "astrova-bag";
export const MAX_QUANTITY = 10; // same limits the server enforces
export const MAX_LINES = 20;

const listeners = new Set<() => void>();
let lines: readonly BagLine[] = load();

function load(): BagLine[] {
  try {
    const saved: unknown = JSON.parse(window.localStorage.getItem(KEY) ?? "[]");
    // Anything on the device could be stale or edited, so keep only well formed lines
    return Array.isArray(saved)
      ? saved.filter(
          (l): l is BagLine =>
            typeof l?.productId === "string" && typeof l.size === "string" &&
            typeof l.color === "string" && Number.isInteger(l.quantity) && l.quantity > 0,
        )
      : [];
  } catch {
    return [];
  }
}

function save(next: readonly BagLine[]): void {
  lines = next;
  try {
    window.localStorage.setItem(KEY, JSON.stringify(next));
  } catch {
    // storage blocked: the bag still works until the page is left
  }
  listeners.forEach((notify) => notify());
}

export const sameLine = (a: BagLine, b: Omit<BagLine, "quantity">): boolean =>
  a.productId === b.productId && a.size === b.size && a.color === b.color;

export function addToBag(item: Omit<BagLine, "quantity">): void {
  const existing = lines.find((l) => sameLine(l, item));
  if (existing) return setQuantity(item, existing.quantity + 1);
  if (lines.length < MAX_LINES) save([...lines, { ...item, quantity: 1 }]);
}

export function setQuantity(item: Omit<BagLine, "quantity">, quantity: number): void {
  const clamped = Math.min(Math.max(quantity, 0), MAX_QUANTITY);
  save(
    clamped === 0
      ? lines.filter((l) => !sameLine(l, item))
      : lines.map((l) => (sameLine(l, item) ? { ...l, quantity: clamped } : l)),
  );
}

export const clearBag = (): void => save([]);

const subscribe = (notify: () => void) => {
  listeners.add(notify);
  return () => void listeners.delete(notify);
};

export const useBag = (): readonly BagLine[] => useSyncExternalStore(subscribe, () => lines);
ASTROVA_EOF

cat > frontend/src/components/AdminHeader.tsx <<'ASTROVA_EOF'
import { useRef } from "react";
import mark from "../assets/mark.svg";
import { ADMIN_VIEWS, type AdminView } from "../pages/adminViews";
import SearchForm from "./SearchForm";

interface Props {
  signedIn: boolean;
  view: AdminView;
  onSearch: (query: string) => void;
}

export default function AdminHeader({ signedIn, view, onSearch }: Props) {
  const menu = useRef<HTMLDetailsElement>(null);
  const close = () => menu.current?.removeAttribute("open");

  return (
    <header className="admin-header">
      {signedIn ? (
        /* <details> opens and closes without extra code, and works from the keyboard */
        <details ref={menu} className="admin-menu">
          <summary className="menu-button" aria-label="Admin menu">
            <span /><span /><span />
          </summary>
          <div className="admin-menu__panel">
            <SearchForm onSearch={(query) => { close(); onSearch(query); }} />
            <nav aria-label="Admin">
              <ul>
                {ADMIN_VIEWS.map(({ id, label }) => (
                  <li key={id}>
                    {/* Only the part after # changes, so the page doesn't reload and you stay signed in */}
                    <a href={`#${id}`} aria-current={view === id ? "page" : undefined} onClick={close}>{label}</a>
                  </li>
                ))}
              </ul>
            </nav>
          </div>
        </details>
      ) : (
        <span aria-hidden="true" />
      )}

      <a href="/" className="header__mark" aria-label="ASTROVA DEPT. home">
        <img src={mark} alt="" width="56" height="56" />
      </a>
      <span aria-hidden="true" /> {/* balances the menu so the logo sits in the middle */}
    </header>
  );
}
ASTROVA_EOF

cat > frontend/src/components/BagLink.tsx <<'ASTROVA_EOF'
import { useBag } from "../cart";

export default function BagLink() {
  const count = useBag().reduce((total, line) => total + line.quantity, 0);
  return (
    <a href="/cart" className="bag" aria-label={`Shopping bag, ${count} ${count === 1 ? "item" : "items"}`}>
      {/* A simple shopping bag: body and handle */}
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <path d="M5 8h14l-1 13H6L5 8z" />
        <path d="M9 10V6.5a3 3 0 0 1 6 0V10" />
      </svg>
      {count > 0 && <span className="bag__count" aria-hidden="true">{count}</span>}
    </a>
  );
}
ASTROVA_EOF

cat > frontend/src/components/ColorField.tsx <<'ASTROVA_EOF'
export const COLOR_SUGGESTIONS = ["Black", "Washed black", "Charcoal", "White", "Cream", "Silver", "Grey", "Navy"];

const parse = (value: string): string[] => value.split(",").map((v) => v.trim()).filter(Boolean);

interface Props {
  value: string; // comma separated, exactly as typed
  onChange: (value: string) => void;
  name?: string;
  required?: boolean;
}

/** A colors box with one tap suggestions underneath. Tapping a chosen one removes it. */
export default function ColorField({ value, onChange, name, required }: Props) {
  const chosen = parse(value);
  const has = (color: string) => chosen.some((c) => c.toLowerCase() === color.toLowerCase());

  const toggle = (color: string) =>
    onChange(
      (has(color) ? chosen.filter((c) => c.toLowerCase() !== color.toLowerCase()) : [...chosen, color]).join(", "),
    );

  return (
    <div className="color-field">
      <label>
        Colors (comma separated)
        <input name={name} value={value} required={required} placeholder="Washed black, Charcoal" onChange={(e) => onChange(e.target.value)} />
      </label>
      <div className="chips" role="group" aria-label="Suggested colors">
        {COLOR_SUGGESTIONS.map((color) => (
          <button key={color} type="button" className="chip" aria-pressed={has(color)} onClick={() => toggle(color)}>
            {has(color) ? "✓ " : "+ "}{color}
          </button>
        ))}
      </div>
    </div>
  );
}
ASTROVA_EOF

cat > frontend/src/components/DesktopNav.tsx <<'ASTROVA_EOF'
import { useEffect, useRef, useState } from "react";
import { fetchProducts } from "../api/products";
import { CATEGORIES, DEPARTMENTS } from "../navigation";

interface Option {
  label: string;
  href: string;
}

const departmentOptions = (slug: string, label: string): Option[] => [
  { label: `All ${label}`, href: `/shop/${slug}` },
  ...CATEGORIES.map((c) => ({ label: c.label, href: `/shop/${slug}/${c.slug}` })),
];

/** "Men", "Women", "Collections" across the top on wide screens. Hover, tap or Enter shows the options. */
export default function DesktopNav() {
  const [open, setOpen] = useState("");
  const [collections, setCollections] = useState<string[] | null>(null); // loaded the first time it's needed
  const nav = useRef<HTMLElement>(null);
  // A short grace period, so cutting a corner on the way to a link doesn't close the panel
  const leaving = useRef<number | undefined>(undefined);
  const stay = () => window.clearTimeout(leaving.current);
  const leave = () => {
    stay();
    leaving.current = window.setTimeout(() => setOpen(""), 200);
  };
  useEffect(() => stay, []);

  function show(label: string) {
    setOpen(label);
    if (label === "Collections" && !collections) {
      // Only collections that have something in them
      fetchProducts().then(
        (all) => setCollections([...new Set(all.map((p) => p.collection).filter(Boolean))].sort()),
        () => setCollections([]),
      );
    }
  }

  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen("");
    const onPress = (e: Event) => !nav.current?.contains(e.target as Node) && setOpen("");
    window.addEventListener("keydown", onKey);
    window.addEventListener("pointerdown", onPress);
    return () => {
      window.removeEventListener("keydown", onKey);
      window.removeEventListener("pointerdown", onPress);
    };
  }, [open]);

  const items = [
    ...DEPARTMENTS.map((d) => ({ label: d.label as string, options: departmentOptions(d.slug, d.label) })),
    {
      label: "Collections",
      options: [
        { label: "All Collections", href: "/collections" },
        ...(collections ?? []).map((name) => ({ label: name, href: `/collections?${new URLSearchParams({ name })}` })),
      ],
    },
  ];

  return (
    <nav ref={nav} className="topnav" aria-label="Main"
      // The panel is inside the nav, so moving down into it doesn't count as leaving
      onPointerEnter={stay} onPointerLeave={(e) => e.pointerType !== "touch" && leave()}>
      <ul>
        {items.map(({ label, options }) => (
          <li key={label}
            // Touch screens have no hover; they use the click below
            onPointerEnter={(e) => e.pointerType !== "touch" && show(label)}
            onBlur={(e) => !e.currentTarget.contains(e.relatedTarget) && e.relatedTarget && setOpen("")}>
            <button type="button" aria-expanded={open === label} onClick={() => show(label)}>{label}</button>
            {open === label && (
              <ul className="topnav__options">
                {options.map((o) => <li key={o.href}><a href={o.href}>{o.label}</a></li>)}
              </ul>
            )}
          </li>
        ))}
      </ul>
    </nav>
  );
}
ASTROVA_EOF

cat > frontend/src/components/Footer.test.tsx <<'ASTROVA_EOF'
import { act, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Footer from "./Footer";

afterEach(() => {
  vi.unstubAllGlobals();
  vi.useRealTimers();
});

function signUp(email: string) {
  fireEvent.change(screen.getByRole("textbox", { name: "Email address" }), { target: { value: email } });
  fireEvent.click(screen.getByRole("button", { name: "Join" }));
}

describe("Footer", () => {
  it("links to the three socials safely", () => {
    render(<Footer />);
    const expected = {
      Instagram: "https://www.instagram.com/astrovadept/",
      TikTok: "https://www.tiktok.com/@astrovadept",
      Pinterest: "https://www.pinterest.com/astrovadept",
    };
    for (const [name, href] of Object.entries(expected)) {
      const link = screen.getByRole("link", { name });
      expect(link).toHaveAttribute("href", href);
      expect(link).toHaveAttribute("rel", "noopener noreferrer");
    }
  });

  it("shows the current year in the copyright line", () => {
    vi.useFakeTimers({ toFake: ["Date"] });
    for (const year of [2026, 2027]) {
      vi.setSystemTime(new Date(year, 5, 1));
      const { unmount } = render(<Footer />);
      expect(screen.getByText(`© ${year} ASTROVA DEPT. All rights reserved.`)).toBeInTheDocument();
      unmount();
    }
  });

  it("has an icon beside each social", () => {
    render(<Footer />);
    expect(screen.getByRole("heading", { name: "ASTROVA's Socials" })).toBeInTheDocument();
    for (const name of ["Instagram", "TikTok", "Pinterest"]) {
      expect(screen.getByRole("link", { name }).querySelector("svg path")).toHaveAttribute("d");
    }
  });

  it("sends the email and confirms", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true });
    vi.stubGlobal("fetch", fetchMock);
    render(<Footer />);
    signUp("fan@example.com");
    expect(await screen.findByText("You're in.")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/subscribe", expect.objectContaining({
      method: "POST",
      body: JSON.stringify({ email: "fan@example.com", website: "" }),
    }));
  });

  it("shows an error and keeps the email when the server fails", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: false, status: 503 }));
    render(<Footer />);
    signUp("fan@example.com");
    expect(await screen.findByText("That didn't go through. Please try again.")).toBeInTheDocument();
    expect(screen.getByRole("textbox", { name: "Email address" })).toHaveValue("fan@example.com");
  });

  it("stays hidden until scrolled into view", () => {
    let scrollIntoView = () => {};
    vi.stubGlobal("IntersectionObserver", class {
      constructor(callback: (entries: { isIntersecting: boolean }[]) => void) {
        scrollIntoView = () => callback([{ isIntersecting: true }]);
      }
      observe() {}
      disconnect() {}
    });
    render(<Footer />);
    const footer = screen.getByRole("contentinfo");
    expect(footer).toHaveClass("footer--waiting");
    act(() => scrollIntoView());
    expect(footer).not.toHaveClass("footer--waiting");
  });

  it("has a contact email", () => {
    render(<Footer />);
    expect(screen.getAllByRole("link", { name: "support@astrovadept.com" })[0]).toHaveAttribute(
      "href",
      "mailto:support@astrovadept.com",
    );
  });
});
ASTROVA_EOF

cat > frontend/src/components/Footer.tsx <<'ASTROVA_EOF'
// Official icon outlines (only these three end up in the build)
import { siInstagram, siPinterest, siTiktok } from "simple-icons";
import { NAV_LINKS } from "../navigation";
import { deviceAsksForLessMotion, setAnimations, useAnimations } from "../preferences";
import SignupForm from "./SignupForm";
import { useReveal } from "./useReveal";

const SOCIALS = [
  { label: "Instagram", href: "https://www.instagram.com/astrovadept/", icon: siInstagram },
  { label: "TikTok", href: "https://www.tiktok.com/@astrovadept", icon: siTiktok },
  { label: "Pinterest", href: "https://www.pinterest.com/astrovadept", icon: siPinterest },
] as const;

const SUPPORT_EMAIL = "support@astrovadept.com";

export default function Footer() {
  // Read at render time, so it rolls over on January 1 with no code change
  const year = new Date().getFullYear();
  const animations = useAnimations();
  const { ref, shown } = useReveal<HTMLElement>(); // fades in when scrolled to

  return (
    <footer ref={ref} className={shown ? "footer" : "footer footer--waiting"}>
      <div className="footer__grid">
        <div className="footer__about">
          <p className="footer__brand">ASTROVA DEPT.</p>
          <h2 className="footer__title footer__contact">Contact</h2>
          <p className="footer__links">
            <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a>
          </p>
        </div>

        <nav aria-label="Footer">
          <h2 className="footer__title">Explore</h2>
          <ul className="footer__links">
            {NAV_LINKS.map(({ label, href }) => (
              <li key={label}>
                <a href={href}>{label}</a>
              </li>
            ))}
          </ul>
        </nav>

        <div>
          <h2 className="footer__title">ASTROVA's Socials</h2>
          <ul className="footer__links">
            {SOCIALS.map(({ label, href, icon }) => (
              <li key={label}>
                {/* New tab, and the other site gets no handle back to ours */}
                <a href={href} target="_blank" rel="noopener noreferrer">
                  {/* Decorative: the name beside it is what screen readers announce */}
                  <svg className="footer__icon" viewBox="0 0 24 24" aria-hidden="true">
                    <path d={icon.path} />
                  </svg>
                  {label}
                </a>
              </li>
            ))}
          </ul>
        </div>

        <SignupForm />
      </div>

      <p className="footer__legal">© {year} ASTROVA DEPT. All rights reserved.</p>
      {!deviceAsksForLessMotion() && (
        <button type="button" className="footer__motion" aria-pressed={animations} onClick={() => setAnimations(!animations)}>
          Animations: {animations ? "On" : "Off"}
        </button>
      )}
    </footer>
  );
}
ASTROVA_EOF

cat > frontend/src/components/Header.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Header from "./Header";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("Header", () => {
  it("shows Men, Women and Collections, with options on demand", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => [{ collection: "Orbit" }, { collection: "" }] }));
    render(<Header />);
    expect(screen.queryByRole("link", { name: "Pants" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Men" }));
    expect(screen.getByRole("link", { name: "Pants" })).toHaveAttribute("href", "/shop/men/pants");
    fireEvent.click(screen.getByRole("button", { name: "Women" }));
    expect(screen.getByRole("link", { name: "All Women" })).toHaveAttribute("href", "/shop/women");
    fireEvent.click(screen.getByRole("button", { name: "Collections" }));
    expect(await screen.findByRole("link", { name: "Orbit" })).toHaveAttribute("href", "/collections?name=Orbit");
    fireEvent.keyDown(window, { key: "Escape" });
    expect(screen.queryByRole("link", { name: "Orbit" })).not.toBeInTheDocument();
  });

  it("opens a search box from the search icon and closes it with Escape", () => {
    render(<Header />);
    expect(screen.queryByRole("searchbox")).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Search" }));
    expect(screen.getByRole("searchbox", { name: "Search products" })).toHaveFocus();
    fireEvent.keyDown(window, { key: "Escape" });
    expect(screen.queryByRole("searchbox")).not.toBeInTheDocument();
  });
});
ASTROVA_EOF

cat > frontend/src/components/Header.tsx <<'ASTROVA_EOF'
import mark from "../assets/mark.svg";
import BagLink from "./BagLink";
import DesktopNav from "./DesktopNav";
import HeaderSearch from "./HeaderSearch";
import Menu from "./Menu";

// Wide screens: logo, links in the middle, search and bag. Phones: menu, logo, bag.
export default function Header() {
  return (
    <header className="header">
      <div className="header__menu">
        <Menu />
      </div>
      <a href="/" className="header__mark" aria-label="ASTROVA DEPT. home">
        <img src={mark} alt="" width="56" height="56" />
      </a>
      <DesktopNav />
      <div className="header__right">
        <HeaderSearch />
        <BagLink />
      </div>
    </header>
  );
}
ASTROVA_EOF

cat > frontend/src/components/HeaderSearch.tsx <<'ASTROVA_EOF'
import { useEffect, useRef, useState } from "react";
import SearchForm from "./SearchForm";

/** A ringed magnifying glass that turns into an X and opens a search bar across the page. */
export default function HeaderSearch() {
  const [open, setOpen] = useState(false);
  const panel = useRef<HTMLDivElement>(null);
  const button = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    if (!open) return;
    panel.current?.querySelector("input")?.focus();
    const close = () => setOpen(false);
    const onKey = (e: KeyboardEvent) => {
      if (e.key !== "Escape") return;
      close();
      button.current?.focus();
    };
    const onPress = (e: Event) => {
      const target = e.target as Node;
      if (!panel.current?.contains(target) && !button.current?.contains(target)) close();
    };
    window.addEventListener("keydown", onKey);
    window.addEventListener("pointerdown", onPress);
    return () => {
      window.removeEventListener("keydown", onKey);
      window.removeEventListener("pointerdown", onPress);
    };
  }, [open]);

  return (
    <div className="header-search">
      <button ref={button} type="button" aria-label={open ? "Close search" : "Search"} aria-expanded={open} onClick={() => setOpen(!open)}>
        <svg className="header-search__lens" viewBox="0 0 24 24" aria-hidden="true">
          <circle cx="10.5" cy="10.5" r="7" />
          <path d="M15.7 15.7 21 21" />
        </svg>
        <svg className="header-search__cross" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18" /></svg>
      </button>
      {open && <div ref={panel} className="header-search__panel"><SearchForm /></div>}
    </div>
  );
}
ASTROVA_EOF

cat > frontend/src/components/Hero.tsx <<'ASTROVA_EOF'
import galaxyAcross from "../assets/galaxy-horizontal.svg";
import galaxyDown from "../assets/galaxy-vertical.svg";
import galaxyAcrossStill from "../assets/galaxy-horizontal-still.svg";
import galaxyDownStill from "../assets/galaxy-vertical-still.svg";
import wordmark from "../assets/wordmark.webp";
import { useAnimations } from "../preferences";
import Showcase from "./Showcase";

// Desktop: logo on the left, products on the right. Phones: logo first, products underneath.
export default function Hero() {
  const animations = useAnimations();

  return (
    <main className="hero">
      <div className="hero__content">
        <h1>
          <img className="hero__wordmark" src={wordmark} alt="ASTROVA DEPT." width="1640" height="667" />
        </h1>
        <p className="hero__tagline">See beyond reality.</p>
        <a className="hero__cta" href="/shop">Shop Now</a>
      </div>
      {/* Decorative streak between logo and products: vertical on desktop, horizontal on phones */}
      <picture className="hero__galaxy">
        <source media="(max-width: 900px)" srcSet={animations ? galaxyAcross : galaxyAcrossStill} />
        <img src={animations ? galaxyDown : galaxyDownStill} alt="" />
      </picture>
      <Showcase />
    </main>
  );
}
ASTROVA_EOF

cat > frontend/src/components/Menu.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import { setAnimations } from "../preferences";
import Menu from "./Menu";

afterEach(() => {
  cleanup();
  setAnimations(true);
});

const openMenu = () => {
  render(<Menu />);
  fireEvent.click(screen.getByRole("button", { name: "Open menu" }));
};

describe("Menu", () => {
  it("opens with search, both departments, collections and settings", () => {
    openMenu();
    expect(screen.getByRole("searchbox", { name: "Search products" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Search" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Home" })).toHaveAttribute("href", "/");
    for (const text of ["Men", "Women", "Collections", "Site settings"]) {
      expect(screen.getByText(text)).toBeInTheDocument();
    }
    const links = [...document.querySelectorAll("a")].map((a) => a.getAttribute("href"));
    for (const d of ["men", "women"]) {
      for (const c of ["t-shirts", "hoodies-jackets", "pants", "shorts"]) {
        expect(links).toContain(`/shop/${d}/${c}`);
      }
    }
  });

  it("slides out on Escape and returns focus to the menu button", async () => {
    openMenu();
    fireEvent.keyDown(window, { key: "Escape" });
    expect(document.querySelector(".drawer--closing")).not.toBeNull();
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
    expect(screen.getByRole("button", { name: "Open menu" })).toHaveFocus();
  });

  it("lets a visitor switch animations off", () => {
    openMenu();
    fireEvent.click(screen.getByText("Site settings"));
    fireEvent.click(screen.getByText("Animations: On"));
    expect(screen.getByText("Animations: Off")).toBeInTheDocument();
  });

  it("clears the search box with one tap", () => {
    openMenu();
    const box = screen.getByRole("searchbox", { name: "Search products" });
    fireEvent.change(box, { target: { value: "tee" } });
    fireEvent.click(screen.getByRole("button", { name: "Clear search" }));
    expect(box).toHaveValue("");
  });

  it("closes on a swipe to the left, but not while scrolling", async () => {
    openMenu();
    const panel = screen.getByRole("dialog");
    const swipe = (x: number, y: number) => {
      fireEvent.touchStart(panel, { touches: [{ clientX: 300, clientY: 300 }] });
      fireEvent.touchEnd(panel, { changedTouches: [{ clientX: x, clientY: y }] });
    };
    swipe(220, 80); // mostly up the page: scrolling
    expect(document.querySelector(".drawer--closing")).toBeNull();
    swipe(180, 310);
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  });

  it("reopens if the button is tapped while it is still closing", async () => {
    openMenu();
    fireEvent.click(screen.getByRole("button", { name: "Close menu" }));
    fireEvent.click(screen.getByRole("button", { name: "Open menu" }));
    await new Promise((done) => setTimeout(done, 200));
    expect(screen.getByRole("dialog")).toBeInTheDocument();
    expect(document.querySelector(".drawer--closing")).toBeNull();
  });
});
ASTROVA_EOF

cat > frontend/src/components/Menu.tsx <<'ASTROVA_EOF'
import { useEffect, useRef, useState, type TouchEvent } from "react";
import { CATEGORIES, DEPARTMENTS } from "../navigation";
import { deviceAsksForLessMotion, setAnimations, useAnimations } from "../preferences";
import SearchForm from "./SearchForm";

const CLOSE_MS = 120; // matches the slide-out in styles.css
const SWIPE_PX = 60; // how far left a finger travels to close the menu

export default function Menu() {
  const [open, setOpen] = useState(false);
  const [closing, setClosing] = useState(false);
  const opener = useRef<HTMLButtonElement>(null);
  const closer = useRef<HTMLButtonElement>(null);
  const animations = useAnimations();
  const touchStart = useRef<{ x: number; y: number } | null>(null);

  // Tapping the three lines while the menu is still sliding away brings it straight back
  const show = () => {
    setClosing(false);
    setOpen(true);
  };

  const finishClosing = () => {
    setOpen(false);
    setClosing(false);
    opener.current?.focus(); // put keyboard users back where they were
  };

  // Let the slide-out play before removing the drawer
  const close = () => (animations ? setClosing(true) : finishClosing());

  const onTouchStart = (event: TouchEvent) => {
    const finger = event.touches[0];
    touchStart.current = { x: finger.clientX, y: finger.clientY };
  };

  const onTouchEnd = (event: TouchEvent) => {
    const start = touchStart.current;
    touchStart.current = null;
    if (!start) return;
    const dx = event.changedTouches[0].clientX - start.x;
    const dy = event.changedTouches[0].clientY - start.y;
    if (dx < -SWIPE_PX && Math.abs(dx) > Math.abs(dy)) close(); // sideways, not scrolling
  };

  useEffect(() => {
    if (!closing) return;
    const timer = window.setTimeout(finishClosing, CLOSE_MS);
    return () => window.clearTimeout(timer);
  }, [closing]);

  useEffect(() => {
    if (!open) return;
    closer.current?.focus();
    document.body.style.overflow = "hidden"; // the page behind shouldn't scroll
    const onKey = (event: KeyboardEvent) => event.key === "Escape" && close();
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = "";
      window.removeEventListener("keydown", onKey);
    };
  }, [open]);

  return (
    <>
      <button ref={opener} type="button" className="menu-button" aria-label="Open menu" aria-expanded={open} onClick={show}>
        <span /><span /><span />
      </button>

      {open && (
        <div className={closing ? "drawer drawer--closing" : "drawer"} onTouchStart={onTouchStart} onTouchEnd={onTouchEnd}>
          <div className="drawer__backdrop" onClick={close} />
          <div className="drawer__panel" role="dialog" aria-modal="true" aria-label="Menu">
            <button ref={closer} type="button" className="drawer__close" aria-label="Close menu" onClick={close}>×</button>

            <SearchForm variant="menu" />

            <nav aria-label="Menu">
              <a className="drawer__link" href="/" aria-current={window.location.pathname === "/" ? "page" : undefined}>Home</a>
              {DEPARTMENTS.map((department) => (
                <details key={department.slug}>
                  <summary>{department.label}</summary>
                  <ul>
                    {CATEGORIES.map((category) => (
                      <li key={category.slug}>
                        <a href={`/shop/${department.slug}/${category.slug}`}>{category.label}</a>
                      </li>
                    ))}
                  </ul>
                </details>
              ))}
              <a className="drawer__link" href="/collections">Collections</a>
              <a className="drawer__link" href="/about">About</a>
              <details>
                <summary>Site settings</summary>
                <ul>
                  <li>
                    <button type="button" className="drawer__setting" aria-pressed={animations} disabled={deviceAsksForLessMotion()} onClick={() => setAnimations(!animations)}>
                      Animations: {animations ? "On" : "Off"}
                    </button>
                    {deviceAsksForLessMotion() && <p className="drawer__note">Your device is set to reduce motion.</p>}
                  </li>
                </ul>
              </details>
            </nav>
          </div>
        </div>
      )}
    </>
  );
}
ASTROVA_EOF

cat > frontend/src/components/PhotoPicker.tsx <<'ASTROVA_EOF'
import type { ChangeEvent } from "react";
import { MAX_PHOTOS, type Photo } from "./usePhotos";

interface Props {
  color: string; // "" for the any color group
  colors: string[];
  photos: Photo[]; // every photo of the product; this box shows its own
  onAdd: (files: File[]) => void;
  onRemove: (id: number) => void;
  onMakeMain: (id: number) => void;
}

export default function PhotoPicker({ color, colors, photos, onAdd, onRemove, onMakeMain }: Props) {
  // A color that was deleted from the list leaves its photos in the any color group
  const groupOf = (p: Photo) => (colors.includes(p.color) ? p.color : "");
  const mine = photos.filter((p) => groupOf(p) === color);
  function pick(event: ChangeEvent<HTMLInputElement>) {
    onAdd([...(event.target.files ?? [])]);
    event.target.value = ""; // so the same file can be picked again after removing it
  }

  return (
    <fieldset className="photos">
      <legend>{color ? `Photos of ${color}` : colors.length ? "Photos for any color" : "Mockup photos"} ({mine.length})</legend>
      <ul>
        {mine.map((photo, i) => {
          const number = photos.indexOf(photo) + 1; // unique across all the boxes
          return (
            <li key={photo.id}>
              <img src={photo.url} alt={`Photo ${number}: ${photo.file.name}`} />
              <button type="button" className="photos__remove" aria-label={`Remove photo ${number}`} onClick={() => onRemove(photo.id)}>×</button>
              {i === 0 ? (
                <span className="photos__main">{color ? "Shown first" : "Main"}</span>
              ) : (
                <button type="button" className="photos__main" aria-label={`Make photo ${number} the main one`} onClick={() => onMakeMain(photo.id)}>Set first</button>
              )}
            </li>
          );
        })}
        {photos.length < MAX_PHOTOS && (
          <li>
            <label className="photos__add">
              <span aria-hidden="true">+</span> Add photos
              <input type="file" aria-label={color ? `Add photos for ${color}` : "Add photos"} accept="image/png,image/jpeg,image/webp" multiple onChange={pick} />
            </label>
          </li>
        )}
      </ul>
    </fieldset>
  );
}
ASTROVA_EOF

cat > frontend/src/components/ProductPreview.tsx <<'ASTROVA_EOF'
import { useState } from "react";
import { formatPrice } from "../api/products";
import type { Photo } from "./usePhotos";

interface Props {
  name: string;
  price: string;
  sizes: string[];
  colors: string[];
  photos: Photo[];
}

/** How the product page will look, updating as the form is filled in. */
export default function ProductPreview({ name, price, sizes, colors, photos }: Props) {
  const [index, setIndex] = useState(0);
  const [color, setColor] = useState("");
  // Tap a color in the preview to see just its photos, as a shopper would
  const own = colors.includes(color) ? photos.filter((p) => p.color === color) : [];
  const visible = own.length ? own : photos;
  const shown = visible.length ? Math.min(index, visible.length - 1) : 0; // a removed photo can't leave a gap
  const step = (by: number) => setIndex((shown + by + visible.length) % visible.length);

  return (
    <aside className="preview" aria-label="Live preview">
      <p className="product__label">Live preview</p>
      <div className="product">
        <div className="product__photos">
          {visible[shown] ? (
            <img key={visible[shown].id} className="preview__photo" src={visible[shown].url} alt={`Preview photo ${shown + 1}`} />
          ) : (
            <span className="preview__empty">Add a photo to see it here</span>
          )}
        </div>
        {visible.length > 1 && (
          <div className="preview__cycle">
            <button type="button" className="chip" aria-label="Previous photo" onClick={() => step(-1)}>‹</button>
            <span>{shown + 1} / {visible.length}</span>
            <button type="button" className="chip" aria-label="Next photo" onClick={() => step(1)}>›</button>
          </div>
        )}
        <p className="product__name">{name || "Product name"}</p>
        <p className="product__price">{formatPrice(Math.round((Number(price) || 0) * 100))}</p>
        <p className="product__label">Size</p>
        <div className="chips">
          {sizes.map((v) => <span key={v} className="chip preview__chip">{v}</span>)}
          {sizes.length === 0 && <span className="product__detail">None yet</span>}
        </div>
        <p className="product__label">Color</p>
        <div className="chips">
          {[...new Set(colors)].map((v) => (
            <button key={v} type="button" className="chip" aria-label={`Preview ${v}`} aria-pressed={color === v}
              onClick={() => { setColor(v); setIndex(0); }}>{v}</button>
          ))}
          {colors.length === 0 && <span className="product__detail">None yet</span>}
        </div>
        <span className="button-dark preview__buy" aria-hidden="true">Buy Now</span>
      </div>
    </aside>
  );
}
ASTROVA_EOF

cat > frontend/src/components/SearchForm.tsx <<'ASTROVA_EOF'
import type { FormEvent } from "react";

interface Props {
  /** Handle the search here instead of opening the shop (the admin panel does this). */
  onSearch?: (query: string) => void;
  /** "menu" is the rounded search inside the store's 3-line menu. */
  variant?: "plain" | "menu";
}

/** Without `onSearch` it is a plain GET form that opens /shop?q=... */
export default function SearchForm({ onSearch, variant = "plain" }: Props) {
  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    if (!onSearch) return;
    event.preventDefault();
    onSearch(String(new FormData(event.currentTarget).get("q") ?? "").trim());
  }

  if (variant === "menu") {
    return (
      <form className="menu-search" role="search" action="/shop">
        <svg className="menu-search__lens" viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.5" cy="10.5" r="7" /><path d="M15.7 15.7 21 21" /></svg>
        {/* enterKeyHint puts "Search" on the phone keyboard's return key */}
        <input type="search" name="q" aria-label="Search products" placeholder="Search the store" enterKeyHint="search" maxLength={100} required />
        {/* A reset button empties the box with no extra code; CSS hides it while the box is empty */}
        <button type="reset" className="menu-search__clear" aria-label="Clear search">×</button>
        <button type="submit" className="menu-search__go" aria-label="Search">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
        </button>
      </form>
    );
  }

  return (
    <form className="drawer__search" role="search" action="/shop" onSubmit={handleSubmit}>
      <input type="search" name="q" aria-label="Search products" placeholder="Search" maxLength={100} required />
      <button type="submit">Search</button>
    </form>
  );
}
ASTROVA_EOF

cat > frontend/src/components/Showcase.test.tsx <<'ASTROVA_EOF'
import { act, cleanup, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import Showcase, { SLIDE_MS } from "./Showcase";

// Only the active slide is exposed to assistive tech, so this is what a visitor sees.
const visible = () => screen.getByRole("img").getAttribute("alt");
const tick = () => act(() => vi.advanceTimersByTime(SLIDE_MS));

describe("Showcase", () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => {
    cleanup();
    vi.useRealTimers();
    vi.unstubAllGlobals();
  });

  it("cycles through every mockup and wraps around", () => {
    render(<Showcase />);
    expect(visible()).toMatch(/cosmic soul/);
    tick();
    expect(visible()).toMatch(/galaxy logo/);
    tick();
    expect(visible()).toMatch(/cap/);
    tick();
    expect(visible()).toMatch(/cosmic soul/);
  });

  it("shows no carousel controls", () => {
    render(<Showcase />);
    expect(screen.queryByRole("button")).toBeNull();
  });

  it("does not rotate for visitors who prefer reduced motion", () => {
    vi.stubGlobal("matchMedia", () => ({ matches: true }));
    render(<Showcase />);
    tick();
    expect(visible()).toMatch(/cosmic soul/);
  });
});
ASTROVA_EOF

cat > frontend/src/components/Showcase.tsx <<'ASTROVA_EOF'
import { useEffect, useState } from "react";
import galaxyTee from "../assets/mockup-galaxy-tee.webp";
import hat from "../assets/mockup-hat.webp";
import soulTee from "../assets/mockup-soul-tee.webp";
import { useAnimations } from "../preferences";

interface Slide {
  readonly name: string;
  readonly src: string;
  readonly alt: string;
}

// Add a product here and it joins the rotation. All images share one canvas size (1255x718).
const SLIDES: readonly Slide[] = [
  { name: "Cosmic soul tee", src: soulTee, alt: "ASTROVA cosmic soul T-shirt, front and back" },
  { name: "Galaxy logo tee", src: galaxyTee, alt: "ASTROVA galaxy logo T-shirt, front and back" },
  { name: "Orbit cap", src: hat, alt: "ASTROVA washed black cap with orbital logo" },
];

export const SLIDE_MS = 5000;

export default function Showcase() {
  const [active, setActive] = useState(0);
  const animations = useAnimations(); // off via Site settings or the device's reduced motion

  useEffect(() => {
    if (!animations) return;
    const timer = window.setInterval(() => setActive((i) => (i + 1) % SLIDES.length), SLIDE_MS);
    return () => window.clearInterval(timer);
  }, [animations]);

  return (
    <section className="showcase" aria-label="Product previews">
      <div className="showcase__stage">
        {SLIDES.map((slide, i) => (
          <img
            key={slide.name}
            className={i === active ? "showcase__slide showcase__slide--active" : "showcase__slide"}
            src={slide.src}
            alt={slide.alt}
            aria-hidden={i !== active}
            width="1255"
            height="718"
          />
        ))}
      </div>
    </section>
  );
}
ASTROVA_EOF

cat > frontend/src/components/SignupForm.tsx <<'ASTROVA_EOF'
import { useState, type FormEvent } from "react";
import { subscribe } from "../api/subscribe";

// The form is always in exactly one of these states
type Status = "idle" | "sending" | "done" | "error";

export default function SignupForm() {
  const [email, setEmail] = useState("");
  const [website, setWebsite] = useState(""); // honeypot
  const [status, setStatus] = useState<Status>("idle");

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); // stop the browser from reloading the page
    setStatus("sending");
    try {
      await subscribe(email, website);
      setStatus("done");
      setEmail("");
    } catch {
      setStatus("error"); // keep what they typed so they can retry
    }
  }

  return (
    <section className="signup" aria-labelledby="signup-title">
      <h2 id="signup-title" className="footer__title">Join the Orbit</h2>
      <p className="footer__muted">Be first to hear about new collections, discounts and updates.</p>

      <form className="signup__form" onSubmit={handleSubmit}>
        <input
          className="signup__input"
          type="email"
          name="email"
          required
          autoComplete="email"
          placeholder="Your email"
          aria-label="Email address"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
        <input
          className="signup__trap"
          type="text"
          name="website"
          tabIndex={-1}
          autoComplete="off"
          aria-hidden="true"
          value={website}
          onChange={(e) => setWebsite(e.target.value)}
        />
        {/* Disabled while sending so a double tap can't submit twice */}
        <button className="signup__button" type="submit" disabled={status === "sending"}>
          {status === "sending" ? "Joining" : "Join"}
        </button>
      </form>

      {/* role="status" makes screen readers announce the result */}
      <p className="signup__status" role="status">
        {status === "done" && "You're in."}
        {status === "error" && "That didn't go through. Please try again."}
      </p>
      <p className="signup__fine">Unsubscribe any time.</p>
    </section>
  );
}
ASTROVA_EOF

cat > frontend/src/components/usePhotos.ts <<'ASTROVA_EOF'
import { useEffect, useRef, useState } from "react";

export const MAX_PHOTOS = 24; // per product, across all colors
export const MAX_PHOTO_BYTES = 5 * 1024 * 1024;
const TYPES = ["image/png", "image/jpeg", "image/webp"];

export interface Photo {
  id: number;
  file: File;
  url: string; // a temporary address for showing the file before it is uploaded
  color: string; // "" is a photo for any color
}

/** The photos picked for a new product. The first one is the main one. */
export function usePhotos() {
  const [photos, setPhotos] = useState<Photo[]>([]);
  const latest = useRef<Photo[]>([]);
  const nextId = useRef(0);
  latest.current = photos;

  const release = (photo: Photo) => photo.url && URL.revokeObjectURL?.(photo.url);
  useEffect(() => () => latest.current.forEach(release), []); // free memory on leaving

  /** Adds to what's there. Returns a message if some files couldn't be taken. */
  function add(files: File[], color = ""): string {
    const good = files.filter((f) => TYPES.includes(f.type) && f.size <= MAX_PHOTO_BYTES);
    const taken = good.slice(0, MAX_PHOTOS - photos.length);
    setPhotos([...photos, ...taken.map((file) => ({ id: nextId.current++, file, url: URL.createObjectURL?.(file) ?? "", color }))]);
    if (good.length < files.length) return "Photos must be PNG, JPEG or WebP, 5 MB or smaller.";
    if (taken.length < good.length) return `Up to ${MAX_PHOTOS} photos per product.`;
    return "";
  }

  function remove(id: number) {
    photos.filter((p) => p.id === id).forEach(release);
    setPhotos(photos.filter((p) => p.id !== id));
  }

  const makeMain = (id: number) =>
    setPhotos([...photos.filter((p) => p.id === id), ...photos.filter((p) => p.id !== id)]);

  function clear() {
    photos.forEach(release);
    setPhotos([]);
  }

  return { photos, add, remove, makeMain, clear };
}
ASTROVA_EOF

cat > frontend/src/components/useReveal.ts <<'ASTROVA_EOF'
import { useEffect, useRef, useState } from "react";

/**
 * Says when an element has been scrolled into view, so it can animate in.
 * Stays true afterwards. Without IntersectionObserver it is true from the start,
 * so content can never be left invisible.
 */
export function useReveal<T extends Element>() {
  const ref = useRef<T>(null);
  const [shown, setShown] = useState(() => typeof IntersectionObserver === "undefined");

  useEffect(() => {
    if (shown || !ref.current) return;
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((entry) => entry.isIntersecting)) setShown(true);
      },
      // Wait until it is a little way up the screen, not just peeking at the bottom edge
      { rootMargin: "0px 0px -12% 0px" },
    );
    observer.observe(ref.current);
    return () => observer.disconnect();
  }, [shown]);

  return { ref, shown };
}
ASTROVA_EOF

cat > frontend/src/main.tsx <<'ASTROVA_EOF'
import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import App from "./App";
import "@fontsource/cormorant-garamond/latin-400.css"; // self-hosted brand serif (headings)
import "@fontsource/jost/latin-400.css"; // clean sans for everything you read
import "./styles.css";

const root = document.getElementById("root");
if (!root) throw new Error("index.html is missing #root");

createRoot(root).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
ASTROVA_EOF

cat > frontend/src/navigation.ts <<'ASTROVA_EOF'
// One place for the site's menus: change a list here and every menu follows.
export const DEPARTMENTS = [
  { slug: "men", label: "Men" },
  { slug: "women", label: "Women" },
] as const;

export const CATEGORIES = [
  { slug: "t-shirts", label: "T-shirts" },
  { slug: "hoodies-jackets", label: "Hoodie & Jackets" },
  { slug: "pants", label: "Pants" },
  { slug: "shorts", label: "Shorts" },
] as const;

export type CategorySlug = (typeof CATEGORIES)[number]["slug"];

// Header and footer links. Vision doesn't have a page yet.
export const NAV_LINKS = [
  { label: "Shop", href: "/shop" },
  { label: "Collections", href: "/collections" },
  { label: "About", href: "/about" },
  { label: "Vision", href: "/#vision" },
] as const;
ASTROVA_EOF

cat > frontend/src/pages/About.test.tsx <<'ASTROVA_EOF'
import { cleanup, render, screen, within } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import App from "../App";

afterEach(() => {
  cleanup();
  window.history.pushState({}, "", "/");
});

describe("About page", () => {
  it("opens at /about with the story and the tagline", () => {
    window.history.pushState({}, "", "/about");
    render(<App />);
    expect(screen.getByRole("heading", { name: "About ASTROVA" })).toBeInTheDocument();
    expect(screen.getByText(/near-death experiences \(NDEs\)/)).toBeInTheDocument();
    expect(screen.getByText("See beyond reality.")).toBeInTheDocument();
  });

  it("is linked from the footer, not the desktop top bar", () => {
    render(<App />);
    expect(screen.getByRole("link", { name: "About" })).toHaveAttribute("href", "/about");
    expect(within(screen.getByRole("navigation", { name: "Main" })).queryByText("About")).not.toBeInTheDocument();
  });
});
ASTROVA_EOF

cat > frontend/src/pages/About.tsx <<'ASTROVA_EOF'
/** The brand story. It's plain text on purpose: edit the sentences here to change the page. */
export default function About() {
  return (
    <main className="about">
      <h1 className="about__title">About ASTROVA</h1>
      <p>
        ASTROVA is the artistic expression of near-death experiences (NDEs) and the ideas surrounding them. What began as
        a fascination with these experiences grew into something more, a way to explore consciousness, the soul,
        existence, and what may lie beyond what we know.
      </p>
      <p>
        The artwork behind ASTROVA is shaped by these experiences and the different perspectives they bring to our
        understanding of reality. Through art and fashion, the goal is to bring these ideas to life and give people
        something they can see, feel, and interpret in their own way.
      </p>
      <p className="about__wish">We hope every day you're able to feel GOD's LOVE and see what we see.</p>
      <p className="about__tagline">See beyond reality.</p>
    </main>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/Admin.test.tsx <<'ASTROVA_EOF'
import { fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Admin from "./Admin";

afterEach(() => vi.unstubAllGlobals());

function signIn(password: string) {
  fireEvent.change(screen.getByLabelText("Password"), { target: { value: password } });
  fireEvent.click(screen.getByRole("button", { name: "Sign in" }));
}

describe("Admin", () => {
  it("shows the logo, and no menu until signed in", () => {
    render(<Admin />);
    expect(screen.getByRole("link", { name: "ASTROVA DEPT. home" })).toBeInTheDocument();
    expect(screen.queryByLabelText("Admin menu")).not.toBeInTheDocument();
  });

  it("shows one category at a time, picked from the menu", async () => {
    const body = { total: 1, last_7_days: 1, daily: [] };
    vi.stubGlobal("fetch", vi.fn(async (url: string) => ({ ok: true, status: 200, json: async () => (url === "/api/products" ? [] : body) })));
    render(<Admin />);
    signIn("secret");
    const heading = (name: string) => screen.queryByRole("heading", { name });
    await screen.findByLabelText("Admin menu");
    expect(heading("Metrics")).toBeInTheDocument();
    expect(heading("Manage Catalog")).not.toBeInTheDocument();
    const links = [...document.querySelectorAll(".admin-menu a")].map((a) => a.getAttribute("href"));
    expect(links).toEqual(["#metrics", "#catalog", "#inventory"]); // nothing from the storefront menu
    window.location.hash = "catalog";
    expect(await screen.findByRole("heading", { name: "Manage Catalog" })).toBeInTheDocument();
    expect(heading("Metrics")).not.toBeInTheDocument();
    fireEvent.change(screen.getByRole("searchbox", { hidden: true }), { target: { value: "tee" } });
    fireEvent.click(screen.getByRole("button", { name: "Search", hidden: true }));
    expect(await screen.findByRole("heading", { name: "Edit Catalog and Inventory" })).toBeInTheDocument();
    window.location.hash = "";
  });

  it("shows metrics after signing in", async () => {
    const body = { total: 12, last_7_days: 5, daily: [{ date: "2026-12-26", count: 2 }] };
    // The catalog section asks for products too, so answer each address with its own data
    const fetchMock = vi.fn(async (url: string) => ({ ok: true, status: 200, json: async () => (url === "/api/products" ? [] : body) }));
    vi.stubGlobal("fetch", fetchMock);
    render(<Admin />);
    signIn("secret-token");
    expect(await screen.findByRole("heading", { name: "Metrics" })).toBeInTheDocument();
    expect(screen.getByText("12")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/admin/metrics", {
      headers: { Authorization: "Bearer secret-token" },
    });
  });

  it("shows nothing when the password is wrong", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: false, status: 401 }));
    render(<Admin />);
    signIn("wrong");
    expect(await screen.findByRole("alert")).toHaveTextContent("That password isn't right.");
    expect(screen.queryByRole("heading", { name: "Metrics" })).not.toBeInTheDocument();
  });
});
ASTROVA_EOF

cat > frontend/src/pages/Admin.tsx <<'ASTROVA_EOF'
import { useEffect, useState, useSyncExternalStore, type FormEvent } from "react";
import { fetchMetrics, type Metrics } from "../api/admin";
import AdminHeader from "../components/AdminHeader";
import EditInventory from "./EditInventory";
import ManageCatalog from "./ManageCatalog";
import { viewFromHash } from "./adminViews";

const watchHash = (notify: () => void) => {
  window.addEventListener("hashchange", notify);
  return () => window.removeEventListener("hashchange", notify);
};

export default function Admin() {
  const view = useSyncExternalStore(watchHash, () => viewFromHash(window.location.hash));
  const [query, setQuery] = useState("");
  // Kept in memory only: a refresh signs you out, and nothing is left on the computer
  const [password, setPassword] = useState("");
  const [metrics, setMetrics] = useState<Metrics | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [version, setVersion] = useState(0);
  const catalogChanged = () => setVersion((v) => v + 1);

  useEffect(() => {
    // Ask search engines not to list this page
    const meta = document.createElement("meta");
    meta.name = "robots";
    meta.content = "noindex";
    document.head.append(meta);
    return () => meta.remove();
  }, []);

  async function load() {
    setBusy(true);
    setError("");
    try {
      setMetrics(await fetchMetrics(password));
    } catch (e) {
      setMetrics(null);
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    void load();
  }

  function search(text: string) {
    setQuery(text);
    window.location.hash = "inventory"; // results are the products you can edit
  }

  function signOut() {
    setQuery("");
    setPassword("");
    setMetrics(null);
  }

  return (
    <>
      <AdminHeader signedIn={metrics !== null} view={view} onSearch={search} />
      <main className="admin">
        <h1 className="admin__title">ASTROVA Admin</h1>

        {!metrics ? (
          <form className="admin__login" onSubmit={handleSubmit}>
            <label htmlFor="password">Password</label>
            <input id="password" type="password" required autoComplete="current-password" value={password} onChange={(e) => setPassword(e.target.value)} />
            <button type="submit" disabled={busy}>Sign in</button>
            {error && <p role="alert">{error}</p>}
          </form>
        ) : (
          <>
            <div className="admin__actions">
              <button type="button" onClick={() => { catalogChanged(); void load(); }} disabled={busy}>Refresh</button>
              <button type="button" onClick={signOut}>Sign out</button>
            </div>

            {/* All three stay loaded and only one shows, so a half typed product isn't lost */}
            <section className="admin__section" hidden={view !== "metrics"}>
              <h2 className="admin__heading">Metrics</h2>
              <dl className="admin__cards">
                <div><dt>Total signups</dt><dd>{metrics.total}</dd></div>
                <div><dt>Last 7 days</dt><dd>{metrics.last_7_days}</dd></div>
                <div><dt>Today</dt><dd>{metrics.daily.at(-1)?.count ?? 0}</dd></div>
              </dl>
              <table className="admin__table">
                <caption>Signups per day, last 14 days (UTC)</caption>
                <thead><tr><th scope="col">Date</th><th scope="col">Signups</th></tr></thead>
                <tbody>
                  {[...metrics.daily].reverse().map((day) => (
                    <tr key={day.date}><td>{day.date}</td><td>{day.count}</td></tr>
                  ))}
                </tbody>
              </table>
            </section>

            <div hidden={view !== "catalog"}>
              <ManageCatalog password={password} version={version} onChange={catalogChanged} />
            </div>
            <div hidden={view !== "inventory"}>
              <EditInventory password={password} version={version} onChange={catalogChanged} query={query} onClearQuery={() => setQuery("")} />
            </div>
          </>
        )}
      </main>
    </>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/Cart.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import BagLink from "../components/BagLink";
import { addToBag, clearBag } from "../cart";
import Cart from "./Cart";
import CheckoutSuccess from "./CheckoutSuccess";

const product = {
  id: "a", name: "Orbit Tee", department: "men", category: "t-shirts",
  price_cents: 4000, sizes: ["M"], colors: ["Black"], collection: "", images: [], inventory: [{ size: "M", color: "Black", quantity: 5 }],
};
const item = { productId: "a", size: "M", color: "Black" };

afterEach(() => {
  cleanup();
  clearBag();
  vi.unstubAllGlobals();
  window.history.replaceState(null, "", "/");
});

const serve = (body: unknown) => vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => body }));

describe("Bag", () => {
  it("counts items on the bag icon", () => {
    addToBag(item);
    addToBag(item);
    render(<BagLink />);
    expect(screen.getByRole("link", { name: "Shopping bag, 2 items" })).toHaveAttribute("href", "/cart");
  });

  it("totals the bag with catalog prices and removes lines", async () => {
    serve([product]);
    addToBag(item);
    render(<Cart />);
    fireEvent.change(await screen.findByLabelText("Quantity of Orbit Tee"), { target: { value: "3" } });
    expect(screen.getByText("$120.00")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Remove Orbit Tee" }));
    expect(screen.getByText(/Your bag is empty/)).toBeInTheDocument();
  });

  it("blocks checkout when something was taken off the shop", async () => {
    serve([]);
    addToBag(item);
    render(<Cart />);
    expect(await screen.findByText("No longer available")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Checkout" })).toBeDisabled();
  });

  it("empties the bag only when returning from payment", () => {
    addToBag(item);
    render(<CheckoutSuccess />);
    render(<BagLink />);
    expect(screen.getByRole("link", { name: "Shopping bag, 1 item" })).toBeInTheDocument();
    cleanup();
    window.history.replaceState(null, "", "/checkout/success?session_id=cs_test_1");
    render(<CheckoutSuccess />);
    render(<BagLink />);
    expect(screen.getByRole("link", { name: "Shopping bag, 0 items" })).toBeInTheDocument();
  });

  it("blocks checkout when there isn't enough stock", async () => {
    serve([{ ...product, inventory: [{ size: "M", color: "Black", quantity: 0 }] }]);
    addToBag(item);
    render(<Cart />);
    expect(await screen.findByText("Sold Out")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Checkout" })).toBeDisabled();
  });
});
ASTROVA_EOF

cat > frontend/src/pages/Cart.tsx <<'ASTROVA_EOF'
import { useEffect, useState } from "react";
import { fetchProducts, formatPrice, imageUrl, photosFor, startCheckout, stockOf, type Product } from "../api/products";
import { MAX_QUANTITY, setQuantity, useBag } from "../cart";

export default function Cart() {
  const lines = useBag();
  const [products, setProducts] = useState<Product[] | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    fetchProducts().then(setProducts, (e: Error) => setError(e.message));
  }, []);

  // Match each saved line to today's catalog
  const rows = lines.map((line) => {
    const product = products?.find((p) => p.id === line.productId);
    const available = product?.sizes.includes(line.size) && product.colors.includes(line.color);
    const stock = available && product ? stockOf(product, line.size, line.color) : 0;
    return { line, stock, product: available ? product : undefined };
  });
  const subtotal = rows.reduce((sum, r) => sum + (r.product?.price_cents ?? 0) * r.line.quantity, 0);
  const blocked = rows.some((r) => !r.product || r.line.quantity > r.stock);

  async function checkout() {
    setBusy(true);
    setError("");
    try {
      window.location.assign(await startCheckout(lines)); // on to Stripe's payment page
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
      setBusy(false);
    }
  }

  return (
    <main className="shop cart">
      <h1 className="shop__title">Your Bag</h1>
      {lines.length === 0 ? (
        <p className="shop__empty">Your bag is empty. <a href="/shop">Shop now</a></p>
      ) : !products ? (
        !error && <p>Loading…</p>
      ) : (
        <>
          <ul className="cart__lines">
            {rows.map(({ line, product, stock }) => (
              <li key={`${line.productId}|${line.size}|${line.color}`}>
                {product?.images[0] && <img src={imageUrl(photosFor(product, line.color)[0] ?? product.images[0])} alt="" />}
                <div className="cart__info">
                  <strong>{product?.name ?? "No longer available"}</strong>
                  <span>{line.size} / {line.color}</span>
                  {product && <span>{formatPrice(product.price_cents)}</span>}
                  {product && line.quantity > stock && (
                    <span className="cart__stock">{stock === 0 ? "Sold Out" : `Only ${stock} left`}</span>
                  )}
                </div>
                {product && (
                  <select aria-label={`Quantity of ${product.name}`} value={line.quantity} onChange={(e) => setQuantity(line, Number(e.target.value))}>
                    {/* Never offer more than is in stock, but keep showing what is already chosen */}
                    {Array.from({ length: Math.max(Math.min(MAX_QUANTITY, stock), line.quantity) }, (_, i) => <option key={i} value={i + 1}>{i + 1}</option>)}
                  </select>
                )}
                <button type="button" className="cart__remove" aria-label={`Remove ${product?.name ?? "item"}`} onClick={() => setQuantity(line, 0)}>Remove</button>
              </li>
            ))}
          </ul>
          <p className="cart__total"><span>Subtotal</span><span>{formatPrice(subtotal)}</span></p>
          {blocked && <p role="alert">Remove or reduce unavailable items to check out.</p>}
          <button type="button" className="button-dark" disabled={busy || blocked} onClick={() => void checkout()}>
            {busy ? "One moment…" : "Checkout"}
          </button>
          <p className="shop__empty">Payment is handled securely by Stripe.</p>
        </>
      )}
      {error && <p role="alert">{error}</p>}
    </main>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/CheckoutSuccess.tsx <<'ASTROVA_EOF'
import { useEffect } from "react";
import { clearBag } from "../cart";

/** Where Stripe sends shoppers after paying. */
export default function CheckoutSuccess() {
  useEffect(() => {
    // Only empty the bag when we arrived from Stripe
    if (new URLSearchParams(window.location.search).has("session_id")) clearBag();
  }, []);

  return (
    <main className="shop cart">
      <h1 className="shop__title">Thank you.</h1>
      <p>Your order is in.</p>
      <p><a className="button-dark" href="/shop">Keep shopping</a></p>
    </main>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/CollectionsEditor.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Product } from "../api/products";
import CollectionsEditor from "./CollectionsEditor";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const base: Product = {
  id: "1", name: "Orbit Tee", department: "men", category: "t-shirts", price_cents: 4000,
  sizes: ["M"], colors: ["Black"], collection: "Orbit", images: [], inventory: [],
};

describe("CollectionsEditor", () => {
  it("renames a collection and adds and removes products", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => ["Orbit"] });
    vi.stubGlobal("fetch", fetchMock);
    const onChange = vi.fn();
    const products = [base, { ...base, id: "2", name: "Void Hoodie", collection: "" }];
    render(<CollectionsEditor password="secret" version={0} products={products} onChange={onChange} />);
    fireEvent.click(await screen.findByText("Orbit (1 product)"));
    const sent = (path: string, method: string, body: object) =>
      waitFor(() => expect(fetchMock).toHaveBeenCalledWith(path, expect.objectContaining({ method, body: JSON.stringify(body) })));

    fireEvent.click(screen.getByRole("button", { name: "Remove Orbit Tee from Orbit" }));
    await sent("/api/admin/products/1/collection", "PUT", { collection: "" });
    await waitFor(() => expect(onChange).toHaveBeenCalledTimes(1));

    fireEvent.change(screen.getByRole("combobox", { name: "Add a product to Orbit" }), { target: { value: "2" } });
    await sent("/api/admin/products/2/collection", "PUT", { collection: "Orbit" });
    await waitFor(() => expect(onChange).toHaveBeenCalledTimes(2));

    fireEvent.change(screen.getByRole("textbox", { name: "Name of Orbit" }), { target: { value: "Nebula" } });
    fireEvent.click(screen.getByRole("button", { name: "Rename" }));
    await sent("/api/admin/collections", "PATCH", { name: "Orbit", new_name: "Nebula" });
  });
});
ASTROVA_EOF

cat > frontend/src/pages/CollectionsEditor.tsx <<'ASTROVA_EOF'
import { useEffect, useState, type FormEvent } from "react";
import { deleteCollection, fetchCollections, renameCollection, setProductCollection, type Product } from "../api/products";

interface Props {
  password: string;
  version: number;
  products: Product[];
  onChange: () => void;
}

/** Rename collections and choose which products are in them. */
export default function CollectionsEditor({ password, version, products, onChange }: Props) {
  const [names, setNames] = useState<string[]>([]);
  const [open, setOpen] = useState(""); // which collection is expanded; survives reloads
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    fetchCollections().then(setNames, (e: Error) => setError(e.message));
  }, [version]);

  async function run(task: () => Promise<void>) {
    setBusy(true);
    setError("");
    try {
      await task();
      onChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function rename(event: FormEvent<HTMLFormElement>, name: string) {
    event.preventDefault();
    const next = String(new FormData(event.currentTarget).get("name") ?? "").trim();
    if (!next || next === name) return;
    void run(async () => {
      await renameCollection(password, name, next);
      setOpen(next);
    });
  }

  function remove(name: string) {
    if (!window.confirm(`Delete the collection "${name}"? Its products stay in your catalog.`)) return;
    void run(() => deleteCollection(password, name));
  }

  return (
    <div className="collections">
      <h3>Collections</h3>
      {error && <p role="alert">{error}</p>}
      {names.length === 0 && <p className="collections__empty">No collections yet. Create one under Manage Catalog.</p>}
      {names.map((name) => {
        const inside = products.filter((p) => p.collection === name);
        const outside = products.filter((p) => p.collection !== name);
        return (
          <details key={name} className="inventory__product" open={open === name}>
            <summary onClick={(e) => { e.preventDefault(); setOpen(open === name ? "" : name); }}>
              {name} ({inside.length} {inside.length === 1 ? "product" : "products"})
            </summary>
            <form className="inline-field" onSubmit={(e) => rename(e, name)}>
              <input name="name" aria-label={`Name of ${name}`} defaultValue={name} maxLength={80} required />
              <button type="submit" disabled={busy}>Rename</button>
            </form>
            <ul className="collections__list">
              {inside.map((p) => (
                <li key={p.id}>
                  <span>{p.name}</span>
                  <button type="button" disabled={busy} aria-label={`Remove ${p.name} from ${name}`}
                    onClick={() => void run(() => setProductCollection(password, p.id, ""))}>Remove</button>
                </li>
              ))}
            </ul>
            <select aria-label={`Add a product to ${name}`} value="" disabled={busy || outside.length === 0}
              onChange={(e) => { const id = e.target.value; void run(() => setProductCollection(password, id, name)); }}>
              <option value="">+ Add a product…</option>
              {outside.map((p) => (
                <option key={p.id} value={p.id}>{p.name}{p.collection ? ` (moves from ${p.collection})` : ""}</option>
              ))}
            </select>
            <button type="button" className="collections__delete" disabled={busy} onClick={() => remove(name)}>Delete collection</button>
          </details>
        );
      })}
    </div>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/EditInventory.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import EditInventory from "./EditInventory";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const product = {
  id: "abc", name: "Orbit Tee", department: "men", category: "t-shirts", price_cents: 4000,
  sizes: ["M"], colors: ["Black"], collection: "", images: [],
  inventory: [{ size: "M", color: "Black", quantity: 0 }],
};

describe("EditInventory", () => {
  it("saves new sizes, colors and counts", async () => {
    const fetchMock = vi.fn(async (url: string, _options?: RequestInit) => ({ ok: true, json: async () => (url === "/api/collections" ? [] : [product]) }));
    vi.stubGlobal("fetch", fetchMock);
    const onChange = vi.fn();
    render(<EditInventory password="secret" version={0} onChange={onChange} />);
    expect(await screen.findByText("Orbit Tee (Sold Out)")).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText("Sizes (comma separated)"), { target: { value: "M, L" } });
    fireEvent.change(screen.getByLabelText("Stock for L Black"), { target: { value: "7" } });
    fireEvent.click(screen.getByRole("button", { name: "Save changes" }));
    await waitFor(() => expect(onChange).toHaveBeenCalled());
    const [url, options] = fetchMock.mock.calls.find(([, o]) => o?.method === "PATCH")!;
    expect(url).toBe("/api/admin/products/abc");
    expect(options!.method).toBe("PATCH");
    expect(JSON.parse(String(options!.body)).inventory).toEqual([
      { size: "M", color: "Black", quantity: 0 },
      { size: "L", color: "Black", quantity: 7 },
    ]);
  });
});
ASTROVA_EOF

cat > frontend/src/pages/EditInventory.tsx <<'ASTROVA_EOF'
import { useEffect, useState, type FormEvent } from "react";
import ColorField from "../components/ColorField";
import CollectionsEditor from "./CollectionsEditor";
import SavedPhotos from "./SavedPhotos";
import { fetchProducts, stockOf, updateProduct, type Product } from "../api/products";

const splitList = (value: string): string[] => [...new Set(value.split(",").map((v) => v.trim()).filter(Boolean))];
const key = (size: string, color: string): string => JSON.stringify([size, color]);

interface EditorProps {
  product: Product;
  password: string;
  onChange: () => void;
}

function ProductEditor({ product, password, onChange }: EditorProps) {
  const [name, setName] = useState(product.name);
  const [price, setPrice] = useState((product.price_cents / 100).toFixed(2));
  const [sizeText, setSizeText] = useState(product.sizes.join(", "));
  const [colorText, setColorText] = useState(product.colors.join(", "));
  // Counts are kept as text so a box can be emptied while typing
  const [counts, setCounts] = useState<Record<string, string>>(() =>
    Object.fromEntries(
      product.sizes.flatMap((s) => product.colors.map((c) => [key(s, c), String(stockOf(product, s, c))])),
    ),
  );
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const sizes = splitList(sizeText);
  const colors = splitList(colorText);
  const total = (product.inventory ?? []).reduce((sum, v) => sum + v.quantity, 0);

  async function save(event: FormEvent) {
    event.preventDefault();
    setError("");
    setMessage("");
    if (!sizes.length || !colors.length) return setError("Keep at least one size and one color.");
    setBusy(true);
    try {
      await updateProduct(password, product.id, {
        name,
        price,
        sizes,
        colors,
        inventory: sizes.flatMap((size) =>
          colors.map((color) => ({ size, color, quantity: Number(counts[key(size, color)] || 0) })),
        ),
      });
      setMessage("Saved.");
      onChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <details className="inventory__product">
      <summary>{product.name} ({total === 0 ? "Sold Out" : `${total} in stock`})</summary>
      <SavedPhotos product={product} password={password} onChange={onChange} />
      <form className="catalog-form" onSubmit={(e) => void save(e)}>
        <label>Name<input value={name} required maxLength={120} onChange={(e) => setName(e.target.value)} /></label>
        <label>Price (USD)<input type="number" value={price} required min="0.01" max="100000" step="0.01" onChange={(e) => setPrice(e.target.value)} /></label>
        <label>Sizes (comma separated)<input value={sizeText} onChange={(e) => setSizeText(e.target.value)} /></label>
        <ColorField value={colorText} onChange={setColorText} />

        <div className="inventory__scroll">
          <table>
            <caption>Inventory</caption>
            <thead>
              <tr><th scope="col">Size</th>{colors.map((c) => <th key={c} scope="col">{c}</th>)}</tr>
            </thead>
            <tbody>
              {sizes.map((size) => (
                <tr key={size}>
                  <th scope="row">{size}</th>
                  {colors.map((color) => {
                    const value = counts[key(size, color)] ?? "0";
                    return (
                      <td key={color}>
                        <input type="number" min="0" max="100000" step="1" inputMode="numeric" aria-label={`Stock for ${size} ${color}`}
                          value={value} onChange={(e) => setCounts({ ...counts, [key(size, color)]: e.target.value })} />
                        {Number(value) === 0 && <span className="inventory__zero">Sold Out</span>}
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <button type="submit" disabled={busy}>{busy ? "Saving…" : "Save changes"}</button>
        {error && <p role="alert">{error}</p>}
        {message && <p role="status">{message}</p>}
      </form>
    </details>
  );
}

interface Props {
  password: string;
  version: number;
  onChange: () => void;
  query?: string; // from the admin menu's search
  onClearQuery?: () => void;
}

export default function EditInventory({ password, version, onChange, query = "", onClearQuery }: Props) {
  const [products, setProducts] = useState<Product[]>([]);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchProducts().then(setProducts, (e: Error) => setError(e.message));
  }, [version]);

  const needle = query.toLowerCase();
  const matches = (p: Product) => [p.name, p.category, p.collection, ...p.colors].join(" ").toLowerCase().includes(needle);

  return (
    <section className="admin__section">
      <h2 className="admin__heading">Edit Catalog and Inventory</h2>
      <CollectionsEditor password={password} version={version} products={products} onChange={onChange} />
      <div className="inventory">
        <h3>Products</h3>
        {error && <p role="alert">{error}</p>}
        {!error && products.length === 0 && <p>Add a product under Manage Catalog first.</p>}
        {query && (
          <p className="inventory__query">
            {products.some(matches) ? `Showing matches for “${query}”.` : `No products match “${query}”.`}{" "}
            <button type="button" onClick={onClearQuery}>Show all</button>
          </p>
        )}
        {/* Hidden rather than removed, so unsaved edits survive a search */}
        {products.map((p) => (
          <div key={p.id} hidden={!matches(p)}>
            <ProductEditor product={p} password={password} onChange={onChange} />
          </div>
        ))}
      </div>
    </section>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/ManageCatalog.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import ManageCatalog from "./ManageCatalog";

beforeEach(() => {
  // jsdom can't turn a file into an address; a real browser can
  URL.createObjectURL = vi.fn(() => "blob:photo");
  URL.revokeObjectURL = vi.fn();
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const product = {
  id: "abc", name: "Orbit Tee", department: "men", category: "t-shirts",
  price_cents: 4000, sizes: ["M"], colors: ["Black"], collection: "", images: [],
};

const addPhotos = (...names: string[]) =>
  fireEvent.change(screen.getByLabelText("Add photos"), {
    target: { files: names.map((n) => new File(["x"], n, { type: "image/png" })) },
  });

describe("ManageCatalog", () => {
  it("asks for a size before sending anything", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [] });
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Pick at least one size.");
    expect(fetchMock).toHaveBeenCalledTimes(2); // only the two lists loaded at the start
  });

  it("sends the sizes and colors with the password", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [] });
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.click(screen.getByRole("checkbox", { name: "L" }));
    fireEvent.change(screen.getByLabelText(/^Colors/), { target: { value: "Black, Charcoal" } });
    addPhotos("front.png");
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const [, options] = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")!;
    expect(options.headers.Authorization).toBe("Bearer secret");
    expect(options.body.getAll("sizes")).toEqual(["L"]);
    expect(options.body.getAll("colors")).toEqual(["Black", "Charcoal"]);
  });

  it("only deletes after the admin confirms", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => [product] });
    vi.stubGlobal("fetch", fetchMock);
    const confirm = vi.fn().mockReturnValue(false);
    vi.stubGlobal("confirm", confirm);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.click(await screen.findByLabelText("Delete Orbit Tee"));
    expect(fetchMock).toHaveBeenCalledTimes(2);
    confirm.mockReturnValue(true);
    fireEvent.click(screen.getByLabelText("Delete Orbit Tee"));
    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/admin/products/abc", expect.objectContaining({ method: "DELETE" })),
    );
  });

  it("picks or creates a collection and adds suggested colors", async () => {
    const fetchMock = vi.fn(async (url: string, _options?: RequestInit) => ({ ok: true, json: async () => (url === "/api/collections" ? ["Orbit"] : []) }));
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    const select = screen.getByRole("combobox", { name: "Collection (optional)" });
    expect(await screen.findByRole("option", { name: "Orbit" })).toBeInTheDocument();
    fireEvent.change(select, { target: { value: "__new__" } });
    fireEvent.change(screen.getByLabelText("Name for the new collection"), { target: { value: "Nebula" } });
    fireEvent.click(screen.getByRole("button", { name: "+ Black" }));
    fireEvent.click(screen.getByRole("button", { name: "+ Cream" }));
    expect(screen.getByLabelText(/^Colors/)).toHaveValue("Black, Cream");
    fireEvent.click(screen.getByRole("button", { name: "✓ Black" }));
    fireEvent.click(screen.getByRole("checkbox", { name: "M" }));
    addPhotos("front.png");
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const body = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")![1]!.body as FormData;
    expect(body.get("collection")).toBe("Nebula");
    expect(body.getAll("colors")).toEqual(["Cream"]);
  });

  it("previews the product and lets photos be flipped through, added and removed", async () => {
    const fetchMock = vi.fn(async (_url: string, _options?: RequestInit) => ({ ok: true, json: async () => [] }));
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    const preview = within(screen.getByRole("complementary", { name: "Live preview" }));
    fireEvent.change(screen.getByLabelText("Product name"), { target: { value: "Soul Tee" } });
    fireEvent.change(screen.getByLabelText("Price (USD)"), { target: { value: "48.5" } });
    expect(preview.getByText("Soul Tee")).toBeInTheDocument();
    expect(preview.getByText("$48.50")).toBeInTheDocument();

    addPhotos("front.png");
    addPhotos("back.png", "side.png");
    expect(preview.getByText("1 / 3")).toBeInTheDocument();
    fireEvent.click(preview.getByRole("button", { name: "Previous photo" }));
    expect(preview.getByText("3 / 3")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Remove photo 3" }));
    expect(preview.getByText("2 / 2")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Make photo 2 the main one" }));
    fireEvent.click(screen.getByRole("checkbox", { name: "M" }));
    fireEvent.change(screen.getByLabelText(/^Colors/), { target: { value: "Black" } });
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const body = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")![1]!.body as FormData;
    expect(body.getAll("images").map((f) => (f as File).name)).toEqual(["back.png", "front.png"]);
  });

  it("uploads photos under each color", async () => {
    const fetchMock = vi.fn(async (_url: string, _options?: RequestInit) => ({ ok: true, json: async () => [] }));
    vi.stubGlobal("fetch", fetchMock);
    render(<ManageCatalog password="secret" version={0} onChange={() => {}} />);
    fireEvent.change(screen.getByLabelText(/^Colors/), { target: { value: "Black, Cream" } });
    const file = (name: string) => ({ target: { files: [new File(["x"], name, { type: "image/png" })] } });
    fireEvent.change(screen.getByLabelText("Add photos for Cream"), file("cream.png"));
    fireEvent.change(screen.getByLabelText("Add photos for Black"), file("black.png"));
    fireEvent.click(screen.getByRole("button", { name: "Preview Black" }));
    expect(screen.getByRole("img", { name: "Preview photo 1" })).toBeInTheDocument();
    fireEvent.click(screen.getByRole("checkbox", { name: "M" }));
    fireEvent.submit(screen.getByRole("form", { name: "Add a product" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/admin/products", expect.anything()));
    const body = fetchMock.mock.calls.find(([url]) => url === "/api/admin/products")![1]!.body as FormData;
    expect(body.getAll("image_colors")).toEqual(["Cream", "Black"]);
  });
});
ASTROVA_EOF

cat > frontend/src/pages/ManageCatalog.tsx <<'ASTROVA_EOF'
import { useEffect, useState, type FormEvent } from "react";
import { createCollection, createProduct, deleteProduct, fetchCollections, fetchProducts, formatPrice, imageUrl, type Product } from "../api/products";
import ColorField from "../components/ColorField";
import PhotoPicker from "../components/PhotoPicker";
import ProductPreview from "../components/ProductPreview";
import { usePhotos } from "../components/usePhotos";
import { CATEGORIES } from "../navigation";

const SIZES = ["XS", "S", "M", "L", "XL", "XXL", "3XL"];
const WAIST_SIZES = ["28", "30", "32", "34", "36", "38"];
const NEW_COLLECTION = "__new__"; // the "create one" choice in the list

/** "Black, Washed grey" -> ["Black", "Washed grey"] */
const splitList = (value: string): string[] => value.split(",").map((v) => v.trim()).filter(Boolean);

interface Props {
  password: string;
  version: number; // bumps when the catalog changes anywhere on the page
  onChange: () => void;
}

export default function ManageCatalog({ password, version, onChange }: Props) {
  const [products, setProducts] = useState<Product[]>([]);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [category, setCategory] = useState("t-shirts");
  const usesWaist = category === "pants" || category === "shorts";
  const [colorText, setColorText] = useState("");
  const [collections, setCollections] = useState<string[]>([]);
  const [collection, setCollection] = useState("");
  const [draft, setDraft] = useState({ name: "", price: "", sizes: [] as string[] }); // for the preview
  const { photos, add, remove: removePhoto, makeMain, clear } = usePhotos();

  function readDraft(form: HTMLFormElement) {
    const data = new FormData(form);
    setDraft({
      name: String(data.get("name") ?? ""),
      price: String(data.get("price") ?? ""),
      sizes: [...data.getAll("sizes").map(String), ...splitList(String(data.get("other_sizes") ?? ""))],
    });
  }

  useEffect(() => {
    fetchProducts().then(setProducts, (e: Error) => setError(e.message));
    fetchCollections().then(setCollections, () => setCollections([]));
  }, [version]);

  async function run(task: () => Promise<string>) {
    setBusy(true);
    setError("");
    setMessage("");
    try {
      setMessage(await task());
      onChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const element = event.currentTarget;
    const form = new FormData(element);

    // Quick checks here for a friendly message; the server checks everything again
    const sizes = [...form.getAll("sizes").map(String), ...splitList(String(form.get("other_sizes")))];
    const colors = splitList(String(form.get("colors")));
    if (!sizes.length) return setError("Pick at least one size.");
    if (!colors.length) return setError("Add at least one color.");
    if (!photos.length) return setError("Add at least one photo.");

    form.delete("other_sizes");
    form.delete("sizes");
    form.delete("colors");
    if (collection === NEW_COLLECTION) {
      const name = String(form.get("new_collection") ?? "").trim();
      if (!name) return setError("Name the new collection, or pick another option.");
      form.set("collection", name);
    }
    form.delete("new_collection");
    sizes.forEach((s) => form.append("sizes", s));
    colors.forEach((c) => form.append("colors", c));
    photos.forEach((p) => {
      form.append("images", p.file);
      form.append("image_colors", colors.includes(p.color) ? p.color : "");
    });

    void run(async () => {
      const saved = await createProduct(password, form);
      element.reset();
      setCategory("t-shirts");
      setColorText("");
      setDraft({ name: "", price: "", sizes: [] });
      clear();
      setCollection("");
      return `Added ${saved.name}.`;
    });
  }

  function addCollection(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const element = event.currentTarget;
    const name = String(new FormData(element).get("name") ?? "").trim();
    if (!name) return setError("Give the collection a name.");
    void run(async () => {
      await createCollection(password, name);
      element.reset();
      return `Created the collection ${name}.`;
    });
  }

  function remove(product: Product) {
    if (!window.confirm(`Delete "${product.name}" and its photos? This can't be undone.`)) return;
    void run(async () => {
      await deleteProduct(password, product.id);
      return `Deleted ${product.name}.`;
    });
  }

  return (
    <section className="admin__section">
      <h2 className="admin__heading">Manage Catalog</h2>

      <form className="collection-create" aria-label="Create a collection" onSubmit={addCollection}>
        <h3>Create a collection</h3>
        <div className="inline-field">
          <input name="name" aria-label="New collection name" maxLength={80} placeholder="Collection name" required />
          <button type="submit" disabled={busy}>Create</button>
        </div>
        {collections.length > 0 && <p className="collection-create__list">Your collections: {collections.join(", ")}</p>}
      </form>

      <form className="catalog-form product-form" aria-label="Add a product" onSubmit={handleSubmit} onChange={(e) => readDraft(e.currentTarget)}>
        <div className="product-form__fields">
        <h3>Add a product</h3>
        <label>Product name<input name="name" required maxLength={120} /></label>
        <label>
          For
          <select name="department" defaultValue="unisex">
            <option value="unisex">Unisex (Men and Women)</option>
            <option value="men">Men</option>
            <option value="women">Women</option>
          </select>
        </label>
        <label>
          Clothing type
          <select name="category" value={category} onChange={(e) => setCategory(e.target.value)}>
            {CATEGORIES.map((c) => <option key={c.slug} value={c.slug}>{c.label}</option>)}
          </select>
        </label>
        <label>Price (USD)<input name="price" type="number" required min="0.01" max="100000" step="0.01" inputMode="decimal" /></label>

        <fieldset>
          <legend>Sizes</legend>
          {(usesWaist ? [...SIZES, ...WAIST_SIZES] : SIZES).map((size) => (
            <label key={size} className="catalog-form__size"><input type="checkbox" name="sizes" value={size} />{size}</label>
          ))}
        </fieldset>
        <label>Starting stock for each size and color<input name="stock" type="number" required min="0" max="100000" step="1" inputMode="numeric" /></label>
        <label>Other sizes (comma separated)<input name="other_sizes" /></label>
        <ColorField name="colors" required value={colorText} onChange={setColorText} />
        <label>
          Collection (optional)
          <select name="collection" value={collection} onChange={(e) => setCollection(e.target.value)}>
            <option value="">No collection</option>
            {collections.map((c) => <option key={c} value={c}>{c}</option>)}
            <option value={NEW_COLLECTION}>+ Create a new collection…</option>
          </select>
        </label>
        {collection === NEW_COLLECTION && (
          <label>Name for the new collection<input name="new_collection" maxLength={80} autoFocus /></label>
        )}
        {/* One box for each color typed above, then one for photos that suit any color */}
        {[...new Set(splitList(colorText)), ""].map((c) => (
          <PhotoPicker key={c} color={c} colors={splitList(colorText)} photos={photos}
            onAdd={(files) => setError(add(files, c))} onRemove={removePhoto} onMakeMain={makeMain} />
        ))}
        </div>
        <ProductPreview name={draft.name} price={draft.price} sizes={draft.sizes} colors={splitList(colorText)} photos={photos} />
        <div className="product-form__submit">
          <button type="submit" disabled={busy}>{busy ? "Saving…" : "Add product"}</button>
          {error && <p role="alert">{error}</p>}
          {message && <p role="status">{message}</p>}
        </div>
      </form>

      <ul className="catalog-list">
        {products.map((p) => (
          <li key={p.id}>
            {p.images[0] && <img src={imageUrl(p.images[0])} alt="" width="56" height="56" />}
            <span>
              <strong>{p.name}</strong>
              <br />
              {p.department} · {CATEGORIES.find((c) => c.slug === p.category)?.label} · {formatPrice(p.price_cents)}
            </span>
            <button type="button" disabled={busy} onClick={() => remove(p)} aria-label={`Delete ${p.name}`}>Delete</button>
          </li>
        ))}
      </ul>
    </section>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/ProductPage.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import ProductPage from "./ProductPage";

const product = {
  id: "1", name: "Cosmic Soul Tee", department: "unisex", category: "t-shirts", price_cents: 4850,
  sizes: ["S", "M", "L"], colors: ["Black", "Cream"], collection: "", images: ["a.webp", "b.webp"],
  inventory: [
    { size: "S", color: "Black", quantity: 3 },
    { size: "M", color: "Cream", quantity: 1 },
  ],
};

const serve = (body: unknown) => vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => body }));

beforeEach(() => window.history.replaceState(null, "", "/product/1"));
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  localStorage.clear();
  window.history.replaceState(null, "", "/");
});

describe("ProductPage", () => {
  it("shows only the colors left in the chosen size, then adds to the bag", async () => {
    serve([product]);
    render(<ProductPage />);
    expect(await screen.findByRole("button", { name: "Black" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByText("3 in stock")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Cream" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "M" }));
    expect(screen.getByRole("button", { name: "Cream" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByRole("button", { name: "Buy Now" })).toBeEnabled();
    fireEvent.click(screen.getByRole("button", { name: "Add to bag" }));
    expect(screen.getByText("Added to your bag.")).toBeInTheDocument();
  });

  it("says Sold Out for a size with nothing left", async () => {
    serve([product]);
    render(<ProductPage />);
    fireEvent.click(await screen.findByRole("button", { name: "L, sold out" }));
    expect(screen.getByRole("button", { name: "Sold Out" })).toBeDisabled();
    expect(screen.queryByRole("button", { name: "Add to bag" })).not.toBeInTheDocument();
  });

  it("switches photos", async () => {
    serve([product]);
    render(<ProductPage />);
    fireEvent.click(await screen.findByRole("button", { name: "Show photo 2" }));
    expect(screen.getByRole("img", { name: "Cosmic Soul Tee, photo 2" })).toBeInTheDocument();
  });

  it("opens on the color from the address and shows that color's photos", async () => {
    window.history.replaceState(null, "", "/product/1?color=Cream");
    serve([{ ...product, image_colors: ["Black", "Cream"] }]);
    render(<ProductPage />);
    expect(await screen.findByRole("button", { name: "Cream" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByRole("img", { name: "Cosmic Soul Tee, photo 1" }).getAttribute("src")).toContain("b.webp");
  });

  it("says when a product is gone", async () => {
    serve([]);
    render(<ProductPage />);
    expect(await screen.findByText("That product isn't here anymore.")).toBeInTheDocument();
  });
});
ASTROVA_EOF

cat > frontend/src/pages/ProductPage.tsx <<'ASTROVA_EOF'
import { useEffect, useState } from "react";
import { fetchProducts, formatPrice, imageUrl, photosFor, startCheckout, stockOf, type Product } from "../api/products";
import { addToBag } from "../cart";

/** "/product/abc" -> "abc" */
export const productIdFrom = (path: string): string => path.split("/").filter(Boolean)[1] ?? "";

function Details({ product }: { product: Product }) {
  // Start on a size that can actually be bought
  // A color picked on the shop card arrives as ?color=
  const [wanted] = useState(() => new URLSearchParams(window.location.search).get("color") ?? "");
  const inStock = product.inventory?.filter((v) => v.quantity > 0) ?? [];
  const first = inStock.find((v) => v.color === wanted) ?? inStock[0];
  const [photo, setPhoto] = useState(0);
  const [size, setSize] = useState(first?.size ?? product.sizes[0] ?? "");
  const [pickedColor, setColor] = useState(first?.color ?? "");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  // Only what's left in this size. Keep the shopper's color if this size has it.
  const available = product.colors.filter((c) => stockOf(product, size, c) > 0);
  const color = available.includes(pickedColor) ? pickedColor : (available[0] ?? "");
  const soldOut = color === "";
  const sizeSoldOut = (s: string) => product.colors.every((c) => stockOf(product, s, c) === 0);
  // This color's photos, then the ones for any color. A color with none shows everything.
  const own = color ? photosFor(product, color) : [];
  const photos = own.length ? [...own, ...photosFor(product, "")] : product.images;
  const shown = photos[photo] ?? photos[0];

  async function buyNow() {
    setBusy(true);
    setMessage("");
    try {
      window.location.assign(await startCheckout([{ productId: product.id, size, color, quantity: 1 }]));
    } catch (e) {
      setMessage(e instanceof Error ? e.message : "Something went wrong.");
      setBusy(false);
    }
  }

  return (
    <div className="detail">
      <div>
        <div className="product__photos">
          {shown && <img key={shown} className="detail__photo" src={imageUrl(shown)} alt={`${product.name}, photo ${photo + 1}`} />}
        </div>
        {photos.length > 1 && (
          <div className="detail__thumbs" role="group" aria-label="Photos">
            {photos.map((name, i) => (
              <button key={name} type="button" aria-label={`Show photo ${i + 1}`} aria-pressed={photo === i} onClick={() => setPhoto(i)}>
                <img src={imageUrl(name)} alt="" />
              </button>
            ))}
          </div>
        )}
      </div>

      <div className="product detail__info">
        <h1 className="shop__title">{product.name}</h1>
        <p className="product__price">{formatPrice(product.price_cents)}</p>
        <p className="product__label">Size</p>
        <div className="chips" role="group" aria-label="Size">
          {product.sizes.map((v) => (
            <button key={v} type="button" className={sizeSoldOut(v) ? "chip chip--out" : "chip"} aria-pressed={size === v}
              aria-label={sizeSoldOut(v) ? `${v}, sold out` : v} onClick={() => { setSize(v); setPhoto(0); setMessage(""); }}>
              {v}
            </button>
          ))}
        </div>
        <p className="product__label">Color</p>
        {/* key: a new size fades its own colors in */}
        <div key={size} className="chips chips--fade" role="group" aria-label="Color">
          {available.map((v) => (
            <button key={v} type="button" className="chip" aria-pressed={color === v} onClick={() => { setColor(v); setPhoto(0); setMessage(""); }}>
              {v}
            </button>
          ))}
          {soldOut && <span className="product__detail">Sold out in {size}</span>}
        </div>
        {!soldOut && <p className="product__detail product__stock">{stockOf(product, size, color)} in stock</p>}
        <button type="button" className="button-dark" disabled={soldOut || busy} onClick={() => void buyNow()}>
          {soldOut ? "Sold Out" : "Buy Now"}
        </button>
        {!soldOut && (
          <button type="button" className="button-light" onClick={() => { addToBag({ productId: product.id, size, color }); setMessage("Added to your bag."); }}>
            Add to bag
          </button>
        )}
        <p className="product__detail" role="status">{message}</p>
      </div>
    </div>
  );
}

export default function ProductPage() {
  const [id] = useState(() => productIdFrom(window.location.pathname));
  const [product, setProduct] = useState<Product | null | undefined>(undefined); // undefined: loading
  const [error, setError] = useState("");

  useEffect(() => {
    fetchProducts().then(
      (all) => setProduct(all.find((p) => p.id === id) ?? null),
      () => setError("The shop isn't available right now."),
    );
  }, [id]);

  return (
    <main className="shop">
      <a className="detail__back" href="/shop">← Back to shop</a>
      {error && <p role="alert">{error}</p>}
      {!error && product === undefined && <p>Loading…</p>}
      {product === null && <p className="shop__empty">That product isn't here anymore.</p>}
      {product && <Details product={product} />}
    </main>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/SavedPhotos.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Product } from "../api/products";
import SavedPhotos from "./SavedPhotos";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

const product: Product = {
  id: "1", name: "Tee", department: "men", category: "t-shirts", price_cents: 4000,
  sizes: ["M"], colors: ["Black", "Cream"], collection: "", images: ["a.webp", "b.webp"],
  image_colors: ["Black", "Black"], inventory: [],
};

describe("SavedPhotos", () => {
  it("uploads to a color, reorders and deletes", async () => {
    const fetchMock = vi.fn().mockResolvedValue({ ok: true });
    vi.stubGlobal("fetch", fetchMock);
    vi.spyOn(window, "confirm").mockReturnValue(true);
    const onChange = vi.fn();
    render(<SavedPhotos product={product} password="secret" onChange={onChange} />);
    const done = (count: number) => waitFor(() => expect(onChange).toHaveBeenCalledTimes(count));

    fireEvent.change(screen.getByLabelText("Add Cream photos to Tee"), {
      target: { files: [new File(["x"], "c.png", { type: "image/png" })] },
    });
    await done(1);
    const [url, options] = fetchMock.mock.calls[0]!;
    expect(url).toBe("/api/admin/products/1/images");
    expect((options.body as FormData).get("color")).toBe("Cream");

    fireEvent.click(screen.getByRole("button", { name: "Show photo 2 first" }));
    await done(2);
    expect(fetchMock.mock.calls[1]![0]).toBe("/api/admin/products/1/images/b.webp/main");
    fireEvent.click(screen.getByRole("button", { name: "Delete photo 1 of Tee" }));
    await done(3);
    expect(fetchMock.mock.calls[2]![1].method).toBe("DELETE");
  });
});
ASTROVA_EOF

cat > frontend/src/pages/SavedPhotos.tsx <<'ASTROVA_EOF'
import { useState, type ChangeEvent } from "react";
import { addProductPhotos, deleteProductPhoto, imageUrl, makeMainPhoto, photosFor, type Product } from "../api/products";

interface Props {
  product: Product;
  password: string;
  onChange: () => void;
}

/** Photos of a product that is already in the catalog, grouped by color. Changes save right away. */
export default function SavedPhotos({ product, password, onChange }: Props) {
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function run(task: () => Promise<void>) {
    setBusy(true);
    setError("");
    try {
      await task();
      onChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  function upload(event: ChangeEvent<HTMLInputElement>, color: string) {
    const files = [...(event.target.files ?? [])];
    event.target.value = "";
    if (files.length) void run(() => addProductPhotos(password, product.id, color, files));
  }

  return (
    <div className="saved-photos">
      {[...product.colors, ""].map((color) => (
        <fieldset key={color} className="photos">
          <legend>{color ? `Photos of ${color}` : "Photos for any color"}</legend>
          <ul>
            {photosFor(product, color).map((name, i) => {
              const number = product.images.indexOf(name) + 1;
              return (
                <li key={name}>
                  <img src={imageUrl(name)} alt={`${product.name}, photo ${number}`} />
                  <button type="button" className="photos__remove" disabled={busy} aria-label={`Delete photo ${number} of ${product.name}`}
                    onClick={() => window.confirm("Delete this photo?") && void run(() => deleteProductPhoto(password, product.id, name))}>×</button>
                  {i === 0 ? (
                    <span className="photos__main">Shown first</span>
                  ) : (
                    <button type="button" className="photos__main" disabled={busy} aria-label={`Show photo ${number} first`}
                      onClick={() => void run(() => makeMainPhoto(password, product.id, name))}>Set first</button>
                  )}
                </li>
              );
            })}
            <li>
              <label className="photos__add">
                <span aria-hidden="true">+</span> Add photos
                <input type="file" multiple disabled={busy} accept="image/png,image/jpeg,image/webp"
                  aria-label={`Add ${color || "any color"} photos to ${product.name}`} onChange={(e) => upload(e, color)} />
              </label>
            </li>
          </ul>
        </fieldset>
      ))}
      {busy && <p role="status">Saving photos…</p>}
      {error && <p role="alert">{error}</p>}
    </div>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/Shop.test.tsx <<'ASTROVA_EOF'
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import Shop, { readShopAddress } from "./Shop";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  window.history.replaceState(null, "", "/");
});

const product = {
  id: "1", name: "Cosmic Soul Tee", department: "unisex", category: "t-shirts",
  price_cents: 4850, sizes: ["S", "M"], colors: ["Washed black"], collection: "Orbit", images: [],
  inventory: [{ size: "S", color: "Washed black", quantity: 2 }, { size: "M", color: "Washed black", quantity: 0 }],
};

const serve = (body: unknown, ok = true) => {
  const fetchMock = vi.fn().mockResolvedValue({ ok, json: async () => body });
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
};

describe("Shop", () => {
  it("reads the department, category and search from the address", () => {
    expect(readShopAddress("/shop/women/hoodies-jackets", "")).toMatchObject({
      title: "Women · Hoodie & Jackets",
      filters: { department: "women", category: "hoodies-jackets" },
    });
    expect(readShopAddress("/shop", "?q=%20tee%20").filters).toEqual({ q: "tee" });
  });

  it("lists matching products as links, with no buying buttons", async () => {
    window.history.replaceState(null, "", "/shop/men/t-shirts");
    const fetchMock = serve([product]);
    render(<Shop />);
    expect(await screen.findByRole("link", { name: /Cosmic Soul Tee/ })).toHaveAttribute("href", "/product/1");
    expect(screen.getByText("$48.50")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /Buy|bag|^[SML]$/ })).not.toBeInTheDocument(); // no sizes or buying here
    expect(screen.getByRole("group", { name: "Colors of Cosmic Soul Tee" })).toHaveTextContent("Washed black");
    expect(fetchMock).toHaveBeenCalledWith("/api/products?department=men&category=t-shirts");
  });

  it("marks a product with nothing left as Sold Out", async () => {
    serve([{ ...product, inventory: [] }]);
    render(<Shop />);
    expect(await screen.findByText("Sold Out")).toBeInTheDocument();
  });

  it("groups the collections page and says when a page is empty", async () => {
    window.history.replaceState(null, "", "/collections");
    serve([product]);
    render(<Shop />);
    expect(await screen.findByRole("heading", { name: "Orbit" })).toBeInTheDocument();
    cleanup();
    serve([]);
    render(<Shop />);
    expect(await screen.findByText(/Nothing here yet/)).toBeInTheDocument();
  });

  it("shows a color's photo when it is pointed at", async () => {
    serve([{ ...product, colors: ["Black", "Cream"], images: ["black.webp", "cream.webp"], image_colors: ["Black", "Cream"] }]);
    const { container } = render(<Shop />);
    const cream = await screen.findByRole("button", { name: "Cream" });
    const shown = () => container.querySelector(".product__photos img")?.getAttribute("src");
    expect(shown()).toContain("black.webp");
    fireEvent.pointerEnter(cream);
    expect(shown()).toContain("cream.webp");
    expect(screen.getByRole("link")).toHaveAttribute("href", "/product/1?color=Cream");
    fireEvent.click(screen.getByRole("button", { name: "Black" }));
    expect(shown()).toContain("black.webp");
  });

  it("shows a single collection when asked for by name", async () => {
    window.history.replaceState(null, "", "/collections?name=Void");
    serve([product, { ...product, id: "2", name: "Void Tee", collection: "Void" }]);
    render(<Shop />);
    expect(await screen.findByText("Void Tee")).toBeInTheDocument();
    expect(screen.queryByText("Cosmic Soul Tee")).not.toBeInTheDocument();
  });

  it("says so when the shop can't be reached", async () => {
    serve(null, false);
    render(<Shop />);
    expect(await screen.findByRole("alert")).toHaveTextContent("isn't available");
  });
});
ASTROVA_EOF

cat > frontend/src/pages/Shop.tsx <<'ASTROVA_EOF'
import { useEffect, useState } from "react";
import { fetchProducts, formatPrice, imageUrl, photosFor, type Product } from "../api/products";
import { CATEGORIES, DEPARTMENTS } from "../navigation";

/** Work out what to show from the address, e.g. /shop/men/pants or /shop?q=hoodie */
export function readShopAddress(path: string, search: string) {
  const [section, departmentSlug, categorySlug] = path.split("/").filter(Boolean);
  const department = DEPARTMENTS.find((d) => d.slug === departmentSlug);
  const category = CATEGORIES.find((c) => c.slug === categorySlug);
  const q = new URLSearchParams(search).get("q")?.trim() ?? "";

  const filters: Record<string, string> = {};
  if (department) filters.department = department.slug;
  if (category) filters.category = category.slug;
  if (q) filters.q = q;

  const collections = section === "collections";
  const title = collections
    ? "Collections"
    : q
      ? `Results for “${q}”`
      : [department?.label, category?.label].filter(Boolean).join(" · ") || "Shop";
  // /collections?name=Orbit shows just that one
  const only = collections ? (new URLSearchParams(search).get("name") ?? "") : "";
  return { title: only || title, filters, collections, only };
}

/** Photo and name open the product page. Pointing at a color shows that color's photo here. */
function ProductCard({ product }: { product: Product }) {
  const [color, setColor] = useState(""); // "" until a color is pointed at
  const soldOut = !product.inventory?.some((v) => v.quantity > 0);
  const forColor = color ? photosFor(product, color) : [];
  const photos = (forColor.length ? forColor : product.images).slice(0, 2);
  const address = `/product/${encodeURIComponent(product.id)}`;

  // Fetch the other colors' photos early so switching is instant
  const preload = () => product.colors.forEach((c) => {
    const name = photosFor(product, c)[0];
    if (name) new Image().src = imageUrl(name);
  });

  return (
    <li className="product" onPointerEnter={preload}>
      <a className="product__link" href={color ? `${address}?${new URLSearchParams({ color })}` : address}>
        {/* The second photo (usually the back) shows on hover */}
        <div className="product__photos">
          {photos.map((name) => (
            <img key={name} src={imageUrl(name)} alt="" loading="lazy" />
          ))}
        </div>
        <h3 className="product__name">{product.name}</h3>
        <p className="product__price">{formatPrice(product.price_cents)}</p>
      </a>
      {/* Outside the link: tapping a color on a phone changes the photo without leaving */}
      <div className="product__colors" role="group" aria-label={`Colors of ${product.name}`}>
        {product.colors.map((c) => (
          <button key={c} type="button" aria-pressed={color === c}
            onPointerEnter={() => setColor(c)} onFocus={() => setColor(c)} onClick={() => setColor(c)}>
            {c}
          </button>
        ))}
      </div>
      {soldOut && <p className="product__detail">Sold Out</p>}
    </li>
  );
}

const Grid = ({ products }: { products: Product[] }) => (
  <ul className="products">
    {products.map((p) => <ProductCard key={p.id} product={p} />)}
  </ul>
);

export default function Shop() {
  const [{ title, filters, collections, only }] = useState(() => readShopAddress(window.location.pathname, window.location.search));
  const [products, setProducts] = useState<Product[] | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchProducts(filters).then(setProducts, () => setError("The shop isn't available right now."));
  }, [filters]);

  // Only products given a collection name appear on the Collections page
  const groups = [...new Set((products ?? []).map((p) => p.collection).filter((name) => name && (!only || name === only)))];
  const empty = products && (collections ? groups.length === 0 : products.length === 0);

  return (
    <main className="shop">
      <h1 className="shop__title">{title}</h1>
      {error && <p role="alert">{error}</p>}
      {!error && !products && <p>Loading…</p>}
      {empty && <p className="shop__empty">Nothing here yet. Check back soon.</p>}
      {products && !collections && <Grid products={products} />}
      {products && collections && groups.map((name) => (
        <section key={name}>
          {!only && <h2 className="shop__collection">{name}</h2>}
          <Grid products={products.filter((p) => p.collection === name)} />
        </section>
      ))}
    </main>
  );
}
ASTROVA_EOF

cat > frontend/src/pages/adminViews.ts <<'ASTROVA_EOF'
// The admin categories. Each is its own screen, picked from the three line menu.
export const ADMIN_VIEWS = [
  { id: "metrics", label: "Metrics" },
  { id: "catalog", label: "Manage Catalog" },
  { id: "inventory", label: "Edit Catalog and Inventory" },
] as const;

export type AdminView = (typeof ADMIN_VIEWS)[number]["id"];

/** "#inventory" -> "inventory"; anything else shows Metrics. */
export const viewFromHash = (hash: string): AdminView =>
  ADMIN_VIEWS.find((v) => `#${v.id}` === hash)?.id ?? "metrics";
ASTROVA_EOF

cat > frontend/src/preferences.ts <<'ASTROVA_EOF'
// The visitor's own choice about movement on the site, remembered on their device.
import { useSyncExternalStore } from "react";

const KEY = "astrova-motion";
const listeners = new Set<() => void>();
let fallback = ""; // used when the browser blocks storage (some private modes)

const read = (): string => {
  try {
    return window.localStorage.getItem(KEY) ?? fallback;
  } catch {
    return fallback;
  }
};

export const deviceAsksForLessMotion = (): boolean =>
  window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false;

export function setAnimations(on: boolean): void {
  fallback = on ? "on" : "off";
  try {
    window.localStorage.setItem(KEY, fallback);
  } catch {
    // keeping it for this visit is enough
  }
  listeners.forEach((notify) => notify());
}

const subscribe = (notify: () => void) => {
  listeners.add(notify);
  return () => void listeners.delete(notify);
};

/** True when things may move: the device allows it and the visitor hasn't switched it off. */
export const useAnimations = (): boolean =>
  useSyncExternalStore(subscribe, () => !deviceAsksForLessMotion() && read() !== "off");
ASTROVA_EOF

cat > frontend/src/styles.css <<'ASTROVA_EOF'
/* Brand tokens: change a colour here and it changes everywhere */
:root {
  --black: #000000; /* header */
  --silver: #d9d9dc; /* text on the header */
  --white: #ffffff; /* page */
  --ink: #0b0b0c; /* text on the page */
  --muted: #606066; /* passes contrast on white */
  --line: #e4e4e7;
  --sans: "Jost", "Helvetica Neue", Arial, sans-serif;
  --serif: "Cormorant Garamond", "Cormorant", Garamond, "Times New Roman", serif;
}

* { box-sizing: border-box; margin: 0; padding: 0; }

body {
  background: var(--white);
  color: var(--ink);
  font-family: var(--sans);
  font-weight: 400;
  line-height: 1.6;
}

#root { display: flex; flex-direction: column; min-height: 100svh; }
/* Header plus page. The page stretches, so a short one still pushes the footer down. */
.page, .first-screen { display: flex; flex-direction: column; flex: 1 0 auto; }
.first-screen { min-height: 100svh; } /* desktop: the hero fills the whole screen */

a { color: inherit; text-decoration: none; }
a:focus-visible { outline: 1px solid currentColor; outline-offset: 4px; }

.header {
  position: relative;
  z-index: 15; /* dropdowns sit above the page */
  display: grid;
  grid-template-columns: 1fr auto 1fr; /* the middle stays centred */
  grid-template-areas: "mark nav right";
  align-items: center;
  min-height: 76px;
  padding: 0 32px;
  background: var(--black);
  color: var(--silver);
}
.header__menu { grid-area: menu; display: none; justify-self: start; }
.header__mark { grid-area: mark; display: flex; justify-self: start; }
.header__right { grid-area: right; display: flex; align-items: center; justify-content: flex-end; gap: 12px; }

/* ---------- Top bar links and their dropdowns ---------- */
.topnav { grid-area: nav; align-self: stretch; }
.topnav > ul { display: flex; height: 100%; list-style: none; }
.topnav > ul > li { display: flex; padding: 0 24px; } /* padding, not gaps: no dead space */
.topnav button { padding: 0 2px; background: none; border: 0; color: inherit; font: inherit; font-size: 13px; letter-spacing: 0.2em; text-transform: uppercase; cursor: pointer; }
.topnav button::after { content: ""; display: block; height: 1px; margin-top: 4px; background: currentColor; transform: scaleX(0); transition: transform 0.25s ease; }
.topnav button:hover::after, .topnav button:focus-visible::after, .topnav button[aria-expanded="true"]::after { transform: scaleX(1); }
/* Positioned against the header, not the word, so it spans the whole screen */
.topnav__options { position: absolute; left: 0; right: 0; top: 100%; height: 50vh; min-height: 320px; overflow-y: auto; display: flex; flex-direction: column; flex-wrap: wrap; justify-content: center; align-content: center; column-gap: 80px; padding: 24px 32px; list-style: none; background: var(--black); border-bottom: 1px solid #333338; animation: fade 0.25s ease both; }
.topnav__options a { display: block; padding: 8px 0; font-family: var(--serif); font-size: 26px; text-align: center; }
.topnav__options a:hover, .topnav__options a:focus-visible { text-decoration: underline; text-underline-offset: 6px; }
@keyframes fade { from { opacity: 0; } }

/* ---------- Search icon ---------- */
.header-search > button { display: grid; place-items: center; width: 44px; height: 44px; background: none; border: 1px solid #3a3a40; border-radius: 50%; color: inherit; cursor: pointer; transition: border-color 0.25s, box-shadow 0.25s; }
.header-search > button:hover, .header-search > button[aria-expanded="true"] { border-color: var(--silver); box-shadow: 0 0 14px rgba(217, 217, 220, 0.35); }
.header-search svg { grid-area: 1 / 1; width: 22px; height: 22px; fill: none; stroke: currentColor; stroke-width: 1.3; stroke-linecap: round; transition: opacity 0.25s, transform 0.35s; }
.header-search__cross, .header-search [aria-expanded="true"] .header-search__lens { opacity: 0; transform: rotate(-90deg) scale(0.6); }
.header-search [aria-expanded="true"] .header-search__cross { opacity: 1; transform: none; }
/* Across the whole page, unrolling downwards, then the line draws out from the middle */
.header-search__panel { position: absolute; left: 0; right: 0; top: 100%; padding: 34px 24px 40px; background: var(--black); border-bottom: 1px solid #333338; animation: unroll 0.35s ease both; }
.header-search__panel .drawer__search { position: relative; display: flex; gap: 12px; width: min(720px, 100%); margin: 0 auto; animation: rise 0.35s 0.12s ease both; }
.header-search__panel .drawer__search::after { content: ""; position: absolute; left: 0; right: 0; bottom: 0; height: 1px; background: var(--silver); animation: draw 0.5s 0.2s ease both; }
.header-search__panel input { flex: 1; min-width: 0; padding: 12px 0; background: none; border: 0; border-radius: 0; color: var(--white); font-family: var(--serif); font-size: 30px; }
.header-search__panel input:focus { outline: none; } /* the drawn line shows where you are */
.header-search__panel button[type="submit"] { padding: 0 8px; background: none; border: 0; color: var(--silver); font: inherit; font-size: 12px; letter-spacing: 0.22em; text-transform: uppercase; cursor: pointer; }
.header-search__panel button[type="submit"]:focus-visible { outline: 1px solid var(--silver); }
@keyframes unroll { from { opacity: 0; clip-path: inset(0 0 100% 0); } to { opacity: 1; clip-path: inset(0); } }
@keyframes draw { from { transform: scaleX(0); } }

/* ---------- Shopping bag icon ---------- */
.bag { position: relative; display: grid; place-items: center; width: 44px; height: 44px; }
.bag svg { width: 24px; height: 24px; fill: none; stroke: currentColor; stroke-width: 1.4; }
.bag__count { position: absolute; top: 2px; right: 0; min-width: 18px; height: 18px; padding: 0 5px; border-radius: 9px; background: var(--silver); color: var(--black); font-size: 11px; line-height: 18px; text-align: center; }

/* ---------- Menu (three lines) and drawer ---------- */
.menu-button { display: grid; align-content: center; gap: 5px; width: 44px; height: 44px; padding: 0 10px; background: none; border: 0; color: inherit; cursor: pointer; }
.menu-button span { display: block; height: 1.5px; background: currentColor; }
.drawer { position: fixed; inset: 0; z-index: 20; text-align: left; }
.drawer__backdrop { position: absolute; inset: 0; background: rgb(0 0 0 / 0.6); }
.drawer__panel { position: relative; width: min(340px, 88vw); height: 100%; overflow-y: auto; padding: 16px 24px 32px; background: var(--black); color: var(--silver); border-right: 1px solid #222226; }
.drawer__close { width: 44px; height: 44px; margin-left: -12px; background: none; border: 0; color: inherit; font-size: 28px; cursor: pointer; }
.drawer__search { display: flex; margin: 8px 0 16px; border: 1px solid #55555c; }
.drawer__search input, .drawer__search button { background: none; border: 0; color: inherit; font: inherit; font-size: 16px; padding: 10px 12px; }
.drawer__search input { flex: 1; min-width: 0; }
.drawer__search button { background: var(--silver); color: var(--black); cursor: pointer; }
.drawer summary, .drawer__link { display: block; padding: 14px 0; border-bottom: 1px solid #222226; font-size: 14px; letter-spacing: 0.18em; text-transform: uppercase; cursor: pointer; }
.drawer summary { display: flex; justify-content: space-between; list-style: none; }
.drawer summary::-webkit-details-marker { display: none; }
.drawer summary::after { content: "+"; }
.drawer details[open] summary::after { content: "−"; }
.drawer ul { list-style: none; padding: 6px 0 6px 12px; }
.drawer ul a, .drawer__setting { display: block; padding: 9px 0; color: #bdbdc4; font: inherit; font-size: 15px; }
.drawer__setting { background: none; border: 0; cursor: pointer; }
.drawer__note { color: #8d8d95; font-size: 13px; }

.hero {
  flex: 1;
  display: grid;
  grid-template-columns: minmax(0, 7fr) 72px minmax(0, 5fr); /* logo | galaxy | products */
  align-items: center;
  gap: 0;
  min-height: 600px;
  overflow: hidden;
  padding: 56px 32px;
  background: var(--black);
  color: var(--silver);
  text-align: center;
}
h1 { width: 100%; }
.hero__wordmark { display: block; width: min(820px, 100%); height: auto; margin: 0 auto; }
.hero__tagline { margin-top: 32px; font-family: var(--serif); text-transform: uppercase; font-size: clamp(15px, 1.8vw, 22px); letter-spacing: 0.35em; }
.hero__cta { display: inline-block; width: min(420px, 100%); margin-top: 40px; padding: 26px 24px; border: 2px solid var(--silver); font-size: 22px; letter-spacing: 0.3em; text-transform: uppercase; transition: background 0.2s, color 0.2s; }
.hero__cta:hover { background: var(--silver); color: var(--black); }
/* Zero-height box so the streak never changes the layout; the image spills out of it */
.hero__galaxy { position: relative; align-self: stretch; pointer-events: none; }
.hero__galaxy img { position: absolute; top: -40px; left: 50%; width: 120px; height: calc(100% + 80px); max-width: none; transform: translateX(-50%) rotate(8deg); }
.showcase { width: 100%; max-width: 900px; justify-self: center; min-width: 0; }
/* Slides are stacked in one grid cell and crossfade. The inner edge fades into the black. */
.showcase__stage { display: grid; mask-image: linear-gradient(to right, transparent, #000 16%); }
.showcase__slide { grid-area: 1 / 1; width: 100%; height: auto; opacity: 0; transform: scale(0.97); transition: opacity 1.2s ease, transform 1.2s ease; }
.showcase__slide--active { opacity: 1; transform: none; }

/* Narrow screens: one column, logo on top and products at the bottom */
@media (max-width: 900px) {
  .first-screen { min-height: 90svh; } /* phones: most of the screen */
  .hero { grid-template-columns: minmax(0, 1fr); align-content: center; min-height: 0; padding: 48px 16px 40px; gap: 8px; overflow: hidden; }
  .hero__galaxy { height: 72px; }
  .hero__galaxy img { top: 50%; width: 110%; height: 90px; transform: translate(-50%, -50%) rotate(-4deg); }
  .showcase__stage { mask-image: linear-gradient(to bottom, transparent, #000 7%); }
  .showcase { width: 74%; } /* smaller than the logo above it */
  .hero__wordmark { width: calc(100% + 16px); max-width: 640px; margin-left: 50%; transform: translateX(-50%); }
}

/* Phones and small tablets: three line menu, logo in the middle, bag. No words, no search icon. */
@media (max-width: 800px) {
  .header { grid-template-areas: "menu mark right"; padding: 0 12px; }
  .hero__cta { width: 220px; margin-top: 28px; padding: 15px 20px; border-width: 1px; font-size: 15px; letter-spacing: 0.25em; }
  .header__menu { display: block; }
  .header__mark { justify-self: center; }
  .topnav, .header-search { display: none; }
  .footer__motion { display: none; } /* it's in the menu here */
}
@media (max-width: 600px) {
  .hero__tagline { letter-spacing: 0.25em; }
}

/* ---------- Footer ---------- */
.footer { border-top: 1px solid var(--line); padding: 64px 32px 28px; }
.footer__grid {
  display: grid;
  grid-template-columns: 1.3fr 0.7fr 1fr 1.6fr;
  gap: 48px;
  max-width: 1200px;
  margin: 0 auto;
}
.footer__title {
  font-family: var(--serif);
  font-size: 20px;
  font-weight: 400;
  letter-spacing: 0.04em;
  margin-bottom: 16px;
}
.footer__brand { font-family: var(--serif); font-size: 26px; letter-spacing: 0.14em; }
.footer__contact { margin: 24px 0 4px; }
.footer__links a { overflow-wrap: anywhere; }
.footer__muted { color: var(--muted); font-size: 15px; }
.footer ul { list-style: none; }
.footer__links a { display: inline-flex; align-items: center; gap: 12px; padding: 7px 0; font-size: 15px; }
.footer__links a:hover { text-decoration: underline; text-underline-offset: 5px; }
.footer__icon { width: 18px; height: 18px; fill: currentColor; }
.footer__legal {
  max-width: 1200px;
  margin: 48px auto 0;
  padding-top: 24px;
  border-top: 1px solid var(--line);
  color: var(--muted);
  font-size: 13px;
}

.signup__form { display: flex; margin-top: 16px; border: 1px solid var(--muted); }
.signup__form:focus-within { border-color: var(--ink); }
.signup__input,
.signup__button { background: transparent; border: 0; color: var(--ink); font-family: var(--sans); }
/* 16px or more stops iPhones zooming in when the field is tapped */
.signup__input { flex: 1; min-width: 0; padding: 12px 14px; font-size: 16px; }
.signup__button { padding: 12px 24px; background: var(--ink); color: var(--white); font-size: 14px; letter-spacing: 0.08em; cursor: pointer; }
.signup__button:hover { background: #333338; }
.signup__button:disabled { opacity: 0.5; cursor: wait; }
.signup__input:focus-visible, .signup__button:focus-visible { outline: 1px solid var(--ink); outline-offset: 2px; }
.signup__trap { position: absolute; left: -9999px; }
.signup__status { min-height: 22px; margin-top: 10px; font-size: 14px; }
.signup__fine { color: var(--muted); font-size: 13px; }

@media (max-width: 900px) {
  .footer__grid { grid-template-columns: 1fr 1fr; gap: 40px 24px; }
  .footer__about, .signup { grid-column: 1 / -1; }
}
@media (max-width: 600px) {
  .footer { padding: 40px 20px 24px; }
  .footer__title { font-size: 16px; margin-bottom: 10px; }
  .footer__brand { font-size: 19px; }
}

/* ---------- Admin ---------- */
.admin { width: min(720px, 100%); margin: 0 auto; padding: 48px 20px; }
.admin__title { font-family: var(--serif); font-weight: 400; font-size: 28px; margin-bottom: 32px; }
.admin button, .admin input { font: inherit; padding: 10px 16px; border: 1px solid var(--muted); background: var(--white); color: var(--ink); }
.admin button { cursor: pointer; }
.admin button[type="submit"] { background: var(--ink); color: var(--white); }
.admin__login { display: grid; gap: 12px; max-width: 360px; margin: 0 auto; }
.admin__title { text-align: center; }
.admin__actions { display: flex; gap: 12px; margin-bottom: 24px; }
.admin__section { border: 1px solid var(--line); }
.admin__section summary { padding: 16px 20px; cursor: pointer; }
.admin__heading { padding: 16px 20px; font-family: var(--serif); font-weight: 400; font-size: 20px; }
.admin__cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 12px; padding: 0 20px; }
.admin__cards div { border: 1px solid var(--line); padding: 16px; }
.admin__cards dt { color: var(--muted); font-size: 14px; }
.admin__cards dd { font-size: 32px; }
.admin__table { width: calc(100% - 40px); margin: 24px 20px; border-collapse: collapse; text-align: left; }
.admin__table caption { text-align: left; color: var(--muted); margin-bottom: 8px; }
.admin__table th, .admin__table td { padding: 8px 0; border-bottom: 1px solid var(--line); }

/* Very narrow phones: keep "ASTROVA's Socials" on one line */
@media (max-width: 360px) {
  .footer h2 { font-size: 15px; letter-spacing: 0; white-space: nowrap; }
}

@media (prefers-reduced-motion: reduce) {
  .showcase__slide { transition: none; }
}

/* ---------- Shop ---------- */
.shop { flex: 1; width: min(1200px, 100%); margin: 0 auto; padding: 48px 20px 64px; }
.shop__title { font-family: var(--serif); font-weight: 400; font-size: 32px; margin-bottom: 24px; }
.shop__collection { font-family: var(--serif); font-weight: 400; font-size: 24px; margin: 32px 0 16px; }
.shop__empty { color: var(--muted); }
.products { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 32px 20px; list-style: none; }
.product__photos { display: grid; aspect-ratio: 4 / 5; margin-bottom: 12px; background: #f4f4f5; }
.product__photos img { grid-area: 1 / 1; width: 100%; height: 100%; object-fit: contain; min-height: 0; }
.product__photos img + img { opacity: 0; transition: opacity 0.3s; }
@media (hover: hover) { .product__photos:hover img + img { opacity: 1; background: #f4f4f5; } }
.product__name { font-weight: 400; font-size: 16px; overflow-wrap: anywhere; }
.product__price { font-size: 15px; }
.product__detail { color: var(--muted); font-size: 13px; overflow-wrap: anywhere; }
@media (max-width: 500px) { .products { grid-template-columns: 1fr 1fr; gap: 24px 12px; } }

/* ---------- Manage Catalog ---------- */
.catalog-form { display: grid; gap: 16px; padding: 4px 20px 20px; }
.catalog-form label { display: grid; gap: 6px; font-size: 14px; min-width: 0; }
.catalog-form input, .admin select { font: inherit; font-size: 16px; padding: 10px 12px; border: 1px solid var(--muted); background: var(--white); color: var(--ink); width: 100%; min-width: 0; }
.catalog-form fieldset { border: 1px solid var(--line); padding: 8px 12px; display: flex; flex-wrap: wrap; gap: 4px 16px; min-width: 0; }
.catalog-form .catalog-form__size { display: flex; align-items: center; min-height: 32px; }
.admin .catalog-form__size input { width: auto; }
.catalog-list { list-style: none; padding: 0 20px 20px; }
.catalog-list li { display: flex; align-items: center; gap: 12px; padding: 10px 0; border-top: 1px solid var(--line); font-size: 14px; }
.catalog-list li span { flex: 1; min-width: 0; overflow-wrap: anywhere; }
.catalog-list img { object-fit: contain; background: #f4f4f5; }

/* ---------- Admin header ---------- */
.admin-header { display: flex; align-items: center; justify-content: space-between; padding: 10px 16px; background: var(--black); color: var(--silver); }
.admin-header > * { width: 56px; }
.admin-menu { position: relative; width: 44px; }
.admin-menu summary { list-style: none; }
.admin-menu summary::-webkit-details-marker { display: none; }
.admin-menu ul { list-style: none; }
.admin-menu__panel { position: absolute; z-index: 20; left: 0; top: 52px; width: 240px; max-height: 70vh; overflow-y: auto; padding: 8px 20px 12px; background: var(--black); border: 1px solid #333338; }
.admin-menu__panel a, .admin-menu__panel p { display: block; padding: 9px 0; font-size: 15px; }
.admin-menu__panel p { margin-top: 6px; border-top: 1px solid #222226; font-size: 12px; letter-spacing: 0.18em; text-transform: uppercase; color: #8d8d95; }

/* ---------- Buying ---------- */
.button-dark { display: inline-block; min-height: 44px; padding: 10px 28px; border: 1px solid var(--ink); background: var(--ink); color: var(--white); font: inherit; letter-spacing: 0.08em; cursor: pointer; }
.button-dark:disabled { opacity: 0.45; cursor: not-allowed; }
.product__options { display: flex; gap: 8px; margin: 8px 0; }
.product__options select, .cart select { flex: 1; min-width: 0; font: inherit; font-size: 16px; padding: 8px; border: 1px solid var(--line); background: var(--white); color: var(--ink); }
.product .button-dark { width: 100%; }
.cart { width: min(720px, 100%); }
.cart__lines { list-style: none; }
.cart__lines li { display: flex; align-items: center; gap: 12px; padding: 16px 0; border-top: 1px solid var(--line); }
.cart__lines img { width: 72px; height: 90px; object-fit: contain; background: #f4f4f5; }
.cart__info { flex: 1; min-width: 0; display: grid; font-size: 14px; overflow-wrap: anywhere; }
.cart select { flex: 0 0 auto; }
.cart__remove { background: none; border: 0; color: var(--muted); font: inherit; font-size: 13px; text-decoration: underline; cursor: pointer; }
.cart__total { display: flex; justify-content: space-between; padding: 16px 0; border-top: 1px solid var(--line); font-size: 18px; }
.cart > .button-dark { width: 100%; }
.cart > p { margin: 12px 0; }

/* ---------- Stock and editing ---------- */
.button-light { width: 100%; min-height: 44px; margin-top: 8px; border: 1px solid var(--ink); background: var(--white); color: var(--ink); font: inherit; letter-spacing: 0.08em; cursor: pointer; }
.cart__stock { color: #a3261b; }
.inventory { padding: 0 20px 20px; }
.inventory__product { border-top: 1px solid var(--line); }
.admin .inventory__product > summary { padding: 14px 0; font-family: var(--sans); font-size: 15px; }
.inventory__product .catalog-form { padding: 0 0 16px; }
.inventory__scroll { overflow-x: auto; }
.inventory table { border-collapse: collapse; font-size: 14px; }
.inventory th, .inventory td { padding: 4px 10px 4px 0; text-align: left; }
.inventory td input { width: 84px; }
.inventory__zero { color: #a3261b; font-size: 12px; display: block; }

/* ---------- Menu and search motion ---------- */
.drawer__backdrop { animation: fade-in 0.14s ease both; }
.drawer__panel { animation: slide-in 0.16s cubic-bezier(0.22, 1, 0.36, 1) both; }
.drawer__panel .menu-search, .drawer__panel nav > * { animation: rise 0.16s ease both; }
.drawer__panel nav > :nth-child(1) { animation-delay: 0.02s; }
.drawer__panel nav > :nth-child(2) { animation-delay: 0.035s; }
.drawer__panel nav > :nth-child(3) { animation-delay: 0.05s; }
.drawer__panel nav > :nth-child(4) { animation-delay: 0.065s; }
.drawer__panel nav > :nth-child(5) { animation-delay: 0.08s; }
.drawer__panel nav > :nth-child(6) { animation-delay: 0.095s; }
.drawer--closing .drawer__panel { animation: slide-out 0.12s ease-in both; }
.drawer--closing .drawer__backdrop { animation: fade-out 0.12s ease both; }
.drawer--closing { pointer-events: none; } /* the page is tappable again at once */
.drawer__close { transition: transform 0.25s ease; }
.drawer__close:hover { transform: rotate(90deg); }
.drawer details[open] > ul, .admin details[open] > :not(summary), .admin__section:not([hidden]) { animation: rise 0.25s ease both; }

.drawer__search { transition: border-color 0.25s, box-shadow 0.25s; }
.drawer__search:focus-within { border-color: var(--silver); box-shadow: 0 0 14px rgb(217 217 220 / 0.3); }
.drawer__search button { transition: letter-spacing 0.25s, background 0.25s; }
.drawer__search button:hover { background: var(--white); letter-spacing: 0.12em; }

.menu-button span { transition: transform 0.25s ease, opacity 0.2s, width 0.25s; width: 100%; }
.menu-button:hover span:nth-child(2) { width: 65%; }
/* Admin menu: the three lines fold into an X while it's open */
.admin-menu[open] summary span:nth-child(1) { transform: translateY(6.5px) rotate(45deg); }
.admin-menu[open] summary span:nth-child(2) { opacity: 0; }
.admin-menu[open] summary span:nth-child(3) { transform: translateY(-6.5px) rotate(-45deg); }
.admin-menu[open] .admin-menu__panel { animation: drop 0.14s cubic-bezier(0.22, 1, 0.36, 1) both; }
.admin-menu__panel .drawer__search { margin-top: 8px; }

@keyframes fade-in { from { opacity: 0; } }
@keyframes fade-out { to { opacity: 0; } }
@keyframes slide-in { from { transform: translateX(-100%); } }
@keyframes slide-out { to { transform: translateX(-100%); } }
@keyframes rise { from { opacity: 0; transform: translateY(8px); } }
@keyframes drop { from { opacity: 0; transform: translateY(-10px); } }

/* ---------- Chips and buttons ---------- */
.chips { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; }
.chips--fade { animation: rise 0.25s ease both; }
.chip, .admin button.chip { min-height: 36px; min-width: 40px; padding: 6px 12px; border: 1px solid #c9c9cf; border-radius: 999px; background: var(--white); color: var(--ink); font: inherit; font-size: 13px; cursor: pointer; }
.chip:hover { border-color: var(--ink); }
.chip[aria-pressed="true"], .admin button.chip[aria-pressed="true"] { background: var(--ink); border-color: var(--ink); color: var(--white); }
.chip--out { color: #85858c; text-decoration: line-through; }
.product__stock { margin-top: 6px; }
.product__label { margin: 10px 0 6px; font-size: 11px; letter-spacing: 0.18em; text-transform: uppercase; color: var(--muted); }
.product .button-dark { margin-top: 14px; }

.button-dark, .button-light, .chip, .admin button, .admin input, .admin select { border-radius: 6px; transition: background 0.2s, color 0.2s, border-color 0.2s, transform 0.12s, opacity 0.2s; }
.chip, .admin button.chip { border-radius: 999px; }
.button-dark:hover:enabled, .admin button[type="submit"]:hover:enabled { background: #2a2a2f; }
.button-light:hover, .admin button:not([type="submit"]):not(.chip):hover:enabled { background: #f1f1f3; }
.button-dark:active:enabled, .button-light:active, .chip:active, .admin button:active:enabled { transform: scale(0.97); }
.admin__section { border-radius: 10px; }
.admin select:focus-visible, .admin input:focus-visible, .admin button:focus-visible, .chip:focus-visible { outline: 2px solid var(--ink); outline-offset: 2px; }

/* ---------- Collections (admin) ---------- */
.admin h3 { font-family: var(--serif); font-weight: 400; font-size: 18px; }
.collection-create { display: grid; grid-template-columns: minmax(0, 1fr); gap: 10px; padding: 4px 20px 20px; border-bottom: 1px solid var(--line); margin-bottom: 16px; }
.collection-create__list, .collections__empty { font-size: 13px; color: var(--muted); overflow-wrap: anywhere; }
.inline-field { display: flex; gap: 8px; margin-bottom: 4px; }
.inline-field input { flex: 1; width: 100%; min-width: 0; }
.collections select { width: 100%; min-width: 0; }
.color-field { display: grid; gap: 8px; min-width: 0; }
.collections { display: grid; grid-template-columns: minmax(0, 1fr); gap: 8px; padding: 0 20px 20px; }
.collections__list { list-style: none; margin: 8px 0; }
.collections__list li { display: flex; justify-content: space-between; align-items: center; gap: 12px; padding: 6px 0; font-size: 14px; }
.collections__list span { overflow-wrap: anywhere; min-width: 0; }
.collections__delete { margin: 10px 0 14px; display: block; }
.admin .collections__delete { color: #a3261b; }

/* ---------- Add a product: photos and live preview ---------- */
.admin { width: min(1040px, 100%); }
.product-form { grid-template-columns: minmax(0, 1fr); }
.product-form__fields, .product-form__submit { display: grid; gap: 16px; min-width: 0; align-content: start; }
@media (min-width: 900px) {
  .product-form { grid-template-columns: minmax(0, 1fr) 320px; column-gap: 32px; grid-template-areas: "fields preview" "submit preview"; }
  .product-form__fields { grid-area: fields; }
  .product-form__submit { grid-area: submit; }
  .preview { grid-area: preview; position: sticky; top: 16px; align-self: start; }
}
.preview { width: min(320px, 100%); justify-self: center; min-width: 0; }
.preview__photo { animation: rise 0.25s ease both; }
.preview__empty { grid-area: 1 / 1; align-self: center; justify-self: center; padding: 16px; text-align: center; font-size: 13px; color: var(--muted); }
.preview__cycle { display: flex; justify-content: center; align-items: center; gap: 14px; margin-bottom: 10px; font-size: 13px; }
.preview__chip { display: inline-flex; align-items: center; justify-content: center; cursor: default; }
.preview__buy { display: block; width: 100%; margin-top: 14px; text-align: center; }
.photos ul { list-style: none; display: grid; grid-template-columns: repeat(auto-fill, minmax(96px, 1fr)); gap: 10px; width: 100%; padding: 4px 0; }
.photos li { position: relative; display: grid; gap: 4px; min-width: 0; }
.photos img { width: 100%; aspect-ratio: 4 / 5; object-fit: contain; background: #f4f4f5; border-radius: 6px; animation: rise 0.25s ease both; }
.admin .photos button.photos__remove { position: absolute; top: 4px; right: 4px; width: 30px; height: 30px; padding: 0; border-radius: 999px; font-size: 18px; line-height: 1; }
.admin .photos .photos__main { padding: 4px; font-size: 12px; text-align: center; }
.catalog-form label.photos__add { position: relative; display: grid; place-content: center; justify-items: center; aspect-ratio: 4 / 5; border: 1px dashed var(--muted); border-radius: 6px; cursor: pointer; text-align: center; }
.photos__add:hover, .photos__add:focus-within { background: #f4f4f5; }
.photos__add span { font-size: 24px; }
.catalog-form .photos__add input { position: absolute; inset: 0; opacity: 0; cursor: pointer; }

/* ---------- Product links and product page ---------- */
.product__colors { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 8px; list-style: none; }
.product__colors button { min-height: 32px; padding: 4px 12px; border: 1px solid var(--line); border-radius: 999px; background: none; color: var(--muted); font: inherit; font-size: 12px; cursor: pointer; transition: border-color 0.2s, color 0.2s; }
.product__colors button[aria-pressed="true"] { border-color: var(--ink); color: var(--ink); }
.saved-photos { display: grid; grid-template-columns: minmax(0, 1fr); gap: 12px; padding: 0 20px 16px; }
.photos, .catalog-form fieldset.photos { min-width: 0; padding: 10px 12px; border: 1px solid var(--line); border-radius: 8px; }
.photos legend { padding: 0 6px; font-size: 13px; }
label.photos__add { position: relative; display: grid; place-content: center; justify-items: center; aspect-ratio: 4 / 5; border: 1px dashed var(--muted); border-radius: 6px; cursor: pointer; text-align: center; }
.photos__add input { position: absolute; inset: 0; opacity: 0; cursor: pointer; width: 100%; }
.product__link { display: block; transition: opacity 0.2s, transform 0.2s; }
.product__link:hover { transform: translateY(-3px); }
.product__link:focus-visible { outline: 2px solid var(--ink); outline-offset: 4px; }
.detail { display: grid; grid-template-columns: minmax(0, 1fr); gap: 28px; margin-top: 16px; animation: rise 0.25s ease both; }
@media (min-width: 800px) {
  .detail { grid-template-columns: minmax(0, 6fr) minmax(0, 5fr); gap: 48px; align-items: start; }
  .detail .product__photos { aspect-ratio: auto; height: min(66svh, 720px); } /* thumbnails stay on screen */
}
.detail__photo { animation: rise 0.25s ease both; }
.detail__thumbs { display: flex; flex-wrap: wrap; gap: 8px; }
.detail__thumbs button { width: 64px; height: 80px; padding: 0; border: 1px solid transparent; border-radius: 6px; background: #f4f4f5; cursor: pointer; transition: border-color 0.2s; }
.detail__thumbs button[aria-pressed="true"] { border-color: var(--ink); }
.detail__thumbs img { width: 100%; height: 100%; object-fit: contain; }
.detail__info { min-width: 0; overflow-wrap: anywhere; }
.detail__info .shop__title { margin-bottom: 4px; }
.detail__back { display: inline-block; padding: 8px 0; font-size: 14px; }

.footer__motion { display: block; margin: 8px auto 0; padding: 8px; background: none; border: 0; color: var(--muted); font: inherit; font-size: 12px; cursor: pointer; }
@media (max-width: 800px) { .footer__motion { display: none; } }

/* The top bar's search drops the drawer's boxed look (must come after the .drawer__search rules) */
.header-search__panel .drawer__search { border: 0; box-shadow: none; }
.header-search__panel .drawer__search input { padding: 12px 0; font-family: var(--serif); font-size: 30px; }
.header-search__panel .drawer__search button { padding: 0 8px; background: none; color: var(--silver); font-size: 12px; letter-spacing: 0.22em; }
.header-search__panel .drawer__search button:hover { color: var(--white); letter-spacing: 0.32em; }
.header-search__panel input::-webkit-search-cancel-button { -webkit-appearance: none; }

/* ---------- Search inside the 3-line menu ---------- */
.menu-search { display: flex; align-items: center; gap: 8px; margin: 12px 0 18px; padding: 0 5px 0 16px; height: 54px; background: #0e0e11; border: 1px solid #3a3a40; border-radius: 999px; transition: border-color 0.15s, box-shadow 0.15s; }
.menu-search:focus-within { border-color: var(--silver); box-shadow: 0 0 16px rgb(217 217 220 / 0.3); }
.menu-search svg { flex: none; width: 20px; height: 20px; fill: none; stroke: currentColor; stroke-width: 1.3; stroke-linecap: round; stroke-linejoin: round; }
/* 16px or more stops iPhones zooming in when the box is tapped */
.menu-search input { flex: 1; min-width: 0; height: 100%; padding: 0; background: none; border: 0; outline: none; color: var(--white); font-family: var(--serif); font-size: 19px; }
.menu-search input::-webkit-search-cancel-button { -webkit-appearance: none; }
.menu-search button { flex: none; display: grid; place-items: center; border: 0; border-radius: 50%; cursor: pointer; }
.menu-search__clear { width: 30px; height: 30px; background: none; color: #8d8d95; font-size: 20px; }
.menu-search input:placeholder-shown ~ .menu-search__clear { display: none; }
.menu-search__go { width: 42px; height: 42px; background: var(--silver); color: var(--black); transition: transform 0.12s; }
.menu-search__go:active { transform: scale(0.9); }
.menu-search button:focus-visible { outline: 2px solid var(--white); outline-offset: 1px; }

/* ---------- About page ---------- */
.about { flex: 1; width: min(680px, 100%); margin: 0 auto; padding: 72px 24px 88px; text-align: center; }
.about__title { margin-bottom: 40px; font-family: var(--serif); font-weight: 400; font-size: clamp(28px, 4vw, 40px); letter-spacing: 0.14em; text-transform: uppercase; }
.about p { margin-bottom: 24px; font-size: 17px; line-height: 1.9; }
.about .about__wish { text-wrap: balance; margin-top: 48px; font-family: var(--serif); font-size: 23px; line-height: 1.6; }
.about .about__tagline { margin: 40px 0 0; font-family: var(--serif); font-size: clamp(15px, 1.8vw, 20px); letter-spacing: 0.35em; text-transform: uppercase; }
@media (max-width: 800px) { .about { padding: 48px 22px 64px; } .about p { font-size: 16px; } }

/* ---------- Footer reveal on scroll ---------- */
.footer { transition: opacity 0.7s ease, transform 0.7s ease; }
.footer--waiting { opacity: 0; transform: translateY(48px); }
/* No motion wanted: never hide it */
[data-motion="off"] .footer--waiting { opacity: 1; transform: none; }
@media (prefers-reduced-motion: reduce) { .footer--waiting { opacity: 1; transform: none; } }

/* Switched off in Site settings, or the device asks for less motion */
[data-motion="off"] *, [data-motion="off"] *::before, [data-motion="off"] *::after { animation: none !important; transition: none !important; }
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation: none !important; transition: none !important; }
}

[hidden] { display: none !important; }
.admin-menu__panel a[aria-current="page"] { color: var(--white); text-decoration: underline; text-underline-offset: 6px; }
.inventory__query { padding-bottom: 12px; font-size: 14px; }
ASTROVA_EOF

cat > frontend/vite.config.ts <<'ASTROVA_EOF'
import react from "@vitejs/plugin-react";
import { defineConfig } from "vitest/config";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173, // matches the backend's default CORS origin
    // Forward /api/* to FastAPI, so it also works when you open the site on your phone
    proxy: { "/api": { target: "http://127.0.0.1:8000", rewrite: (path) => path.replace(/^\/api/, "") } },
  },
  test: { environment: "jsdom", setupFiles: "./src/test-setup.ts" },
});
ASTROVA_EOF

echo "==> Backend: dependencies and tests"
cd backend
if [ -f .venv/bin/python ]; then VPY=.venv/bin/python; else VPY=.venv/Scripts/python.exe; fi
[ -f "$VPY" ] || fail "backend/.venv is missing."
"$VPY" -m pip install --quiet -r requirements-dev.txt
"$VPY" -m pytest -q

echo "==> Frontend: dependencies, tests, build"
cd ../frontend
npm install --no-fund
npm test
npm run build

cat <<'ASTROVA_EOF'

==> Update applied. Nothing has been committed or pushed. From the astrova-dept folder:

  git rm --cached --ignore-unmatch update-astrovadept.sh   # scripts don't belong in the repo
  git add -A
  git status        # check: no .db, .env or .sh files being added
  git commit -m "Add an About page"
  git push origin dev
ASTROVA_EOF
