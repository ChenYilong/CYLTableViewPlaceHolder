// Copies CYLTabBarController's cyl-animated-item component (CYLAnimatedItem for WeChat Mini Program) into this
// package, at the commit the repository's Cartfile pins, while the upstream package is unpublished (CYLTabBarController
// docs/Animated-Item.md allows a copy of src/cyl-animated-item). Copied unchanged:
//   src/cyl-animated-item/           the component and its render model (cyl_animated_item_model.js, placeholder image)
//   src/cyl-animation-placeholder/   the default of its abstract nodes (cyl-lottie-view, cyl-pag-view, …)
//   src/cyl-dealloc-block-executor/  upstream's vendored CYLDeallocBlockExecutor (MIT, its own LICENSE and VENDORED.md),
//                                    which cyl-animated-item requires from b0887513 on (lifecycle and animation events)
//   src/cyl-badge/                   CYLBadge's component and model, which cyl-placeholder draws its badge with
//   src/cyl-utils/                   CYLUtils' entry, which cyl-animated-item requires (it forwards to the executor above)
//   test/cyl_animated_item.test.js   upstream's node tests of the model (run by `npm test`)
// plus the upstream src/LICENSE as LICENSE.CYLTabBarController in each folder and src/cyl-animated-item/UPSTREAM_COMMIT.
// Never edit the copied files: adapt this package's components instead, and run this script again after the Cartfile
// moves (`npm run sync-animated-item`). With --check (`npm run check-animated-item`) it writes nothing: it lists the files
// that differ from the Cartfile's commit (line endings ignored) and exits 1 when there are any.
//
// Source: the git objects of a CYLTabBarController checkout (CYL_TABBAR_DIR, else the repository's
// Carthage/Checkouts/CYLTabBarController that `bash scripts/cyltabbarcontroller-checkout.sh` creates). Files are read
// with `git show <commit>:<path>`, so the copy is the Cartfile's commit whatever the checkout's HEAD is.
'use strict'
const fs = require('fs')
const path = require('path')
const { execFileSync } = require('child_process')

const pkg = path.resolve(__dirname, '..')
const repository = path.resolve(pkg, '../..')
const UPSTREAM = 'CrossPlatform/wechat-miniprogram-cyltabbar'
const COPIES = [
  { from: `${UPSTREAM}/src/cyl-animated-item`, to: 'src/cyl-animated-item' },
  { from: `${UPSTREAM}/src/cyl-animation-placeholder`, to: 'src/cyl-animation-placeholder' },
  { from: `${UPSTREAM}/src/cyl-dealloc-block-executor`, to: 'src/cyl-dealloc-block-executor' },
  { from: `${UPSTREAM}/src/cyl-badge`, to: 'src/cyl-badge' },
  { from: `${UPSTREAM}/src/cyl-utils`, to: 'src/cyl-utils' },
]
const TEST = { from: `${UPSTREAM}/test/cyl_animated_item.test.js`, to: 'test/cyl_animated_item.test.js' }
const LICENSE = { from: `${UPSTREAM}/src/LICENSE`, name: 'LICENSE.CYLTabBarController' }

/** The CYLTabBarController commit pinned by the repository's Cartfile. */
function cartfileCommit() {
  const cartfile = fs.readFileSync(path.join(repository, 'Cartfile'), 'utf8')
  const match = cartfile.match(/^github\s+"ChenYilong\/CYLTabBarController"\s+"([0-9a-f]{40})"/m)
  if (!match) throw new Error('Cartfile does not pin ChenYilong/CYLTabBarController to a 40-character commit.')
  return match[1]
}

function git(checkout, args, encoding = 'utf8') {
  return execFileSync('git', ['-C', checkout, ...args], { encoding, maxBuffer: 64 * 1024 * 1024 })
}

/** Every file under `folder`, relative to the package, with forward slashes. */
function filesUnder(folder) {
  const root = path.join(pkg, folder)
  if (!fs.existsSync(root)) return []
  return fs.readdirSync(root, { withFileTypes: true }).flatMap((entry) => {
    const relative = `${folder}/${entry.name}`
    return entry.isDirectory() ? filesUnder(relative) : [relative]
  })
}

/** Equal apart from line endings: a Windows checkout may have CRLF where the commit has LF. */
function sameContent(left, right) {
  const normalized = (buffer) => buffer.toString('latin1').split('\r\n').join('\n')
  return left.equals(right) || normalized(left) === normalized(right)
}

/** Compares the package with the expected copy without writing anything; returns the differences. */
function differences(expected) {
  const found = []
  for (const [relative, content] of expected) {
    const file = path.join(pkg, relative)
    if (!fs.existsSync(file)) found.push(`missing:   ${relative}`)
    else if (!sameContent(fs.readFileSync(file), content)) found.push(`different: ${relative}`)
  }
  for (const copy of COPIES) {
    for (const relative of filesUnder(copy.to)) {
      if (!expected.has(relative)) found.push(`extra:     ${relative}`)
    }
  }
  return found.sort()
}

function main(args) {
  const unknown = args.filter((argument) => argument !== '--check')
  if (unknown.length) {
    console.error(`Unknown argument: ${unknown.join(' ')}. Usage: sync-cyl-animated-item.js [--check]`)
    process.exit(2)
  }
  const commit = cartfileCommit()
  const checkout = process.env.CYL_TABBAR_DIR || path.join(repository, 'Carthage/Checkouts/CYLTabBarController')
  try {
    git(checkout, ['cat-file', '-e', `${commit}^{commit}`])
  } catch (error) {
    console.error(`CYLTabBarController commit ${commit} is not in ${checkout}. Run "bash scripts/cyltabbarcontroller-checkout.sh" ` +
      'in the repository root, or set CYL_TABBAR_DIR to a checkout that has it.')
    process.exit(1)
  }
  const show = (file) => git(checkout, ['show', `${commit}:${file}`], 'buffer')
  // The whole copy is read before anything is removed, so a missing upstream folder leaves the package as it was.
  const expected = new Map()
  const license = show(LICENSE.from)
  for (const copy of COPIES) {
    const files = git(checkout, ['ls-tree', '-r', '--name-only', commit, '--', copy.from]).split('\n').filter(Boolean)
    if (!files.length) throw new Error(`${copy.from} does not exist at ${commit}.`)
    for (const file of files) expected.set(`${copy.to}/${path.posix.relative(copy.from, file)}`, show(file))
    expected.set(`${copy.to}/${LICENSE.name}`, license)
  }
  expected.set(TEST.to, show(TEST.from))
  expected.set('src/cyl-animated-item/UPSTREAM_COMMIT', Buffer.from([
    'repository: https://github.com/ChenYilong/CYLTabBarController',
    `commit: ${commit}`,
    `paths: ${COPIES.map((copy) => copy.from).join(', ')}, ${TEST.from}`,
    `license: MIT, ${LICENSE.name} in each copied folder (the same commit's ${LICENSE.from})`,
    'copied unchanged by scripts/sync-cyl-animated-item.js (npm run sync-animated-item) at the commit of the repository Cartfile; do not edit',
    '',
  ].join('\n')))

  if (args.includes('--check')) {
    const found = differences(expected)
    if (found.length) {
      console.error(found.join('\n'))
      console.error(`error: ${found.length} file(s) differ from CYLTabBarController ${commit}; run "npm run sync-animated-item"`)
      process.exit(1)
    }
    console.log(`${expected.size} files match CYLTabBarController ${commit}`)
    return
  }
  for (const copy of COPIES) fs.rmSync(path.join(pkg, copy.to), { recursive: true, force: true })
  for (const [relative, content] of expected) {
    const destination = path.join(pkg, relative)
    fs.mkdirSync(path.dirname(destination), { recursive: true })
    fs.writeFileSync(destination, content)
  }
  console.log(`synced ${expected.size} files from ${commit}`)
}

main(process.argv.slice(2))
