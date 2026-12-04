# Move existing config files into a dotfiles stow package and symlink them back.
# Usage: stow-adopt <package> <path> [...]
# Paths are relative to ~ (.config/foo) or absolute inside ~ (~/.config/foo).
function stow-adopt --argument-names pkg
    if test (count $argv) -lt 2
        echo "usage: stow-adopt <package> <path> [<path> ...]"
        return 1
    end

    set -l stow_dir ~/dotfiles/home
    set -l stow_opts --no-folding --ignore='^setup\.sh' -d $stow_dir -t ~

    # Normalize to paths relative to ~ and validate all of them before touching anything.
    # These checks guarantee that rollback only ever touches files this call created.
    set -l paths
    for p in $argv[2..-1]
        set p (string replace -r "^$HOME/" '' -- $p)
        if string match -q -- '/*' $p
            echo "error: $p is outside ~" >&2
            return 1
        end
        if test -L ~/$p
            echo "error: ~/$p is already a symlink" >&2
            return 1
        end
        if not test -e ~/$p
            echo "error: ~/$p does not exist (paths are relative to ~, not the current directory)" >&2
            return 1
        end
        if test -e ~/$p.bak; or test -L ~/$p.bak
            echo "error: ~/$p.bak already exists, remove it first" >&2
            return 1
        end
        if test -e $stow_dir/$pkg/$p; or test -L $stow_dir/$pkg/$p
            echo "error: $stow_dir/$pkg/$p already exists in the repo" >&2
            return 1
        end
        set -a paths $p
    end

    # Copy into the repo, then move originals aside (otherwise the dry run always reports conflicts)
    for p in $paths
        mkdir -p $stow_dir/$pkg/(dirname $p)
        and cp -R ~/$p $stow_dir/$pkg/$p
        and mv ~/$p ~/$p.bak
        and echo "moved ~/$p -> ~/$p.bak"
        or begin
            echo "copy/move of ~/$p failed - rolling back" >&2
            __stow_adopt_rollback $stow_dir/$pkg $paths
            return 1
        end
    end

    if not stow $stow_opts -n -v $pkg
        echo "stow dry run failed - rolling back" >&2
        __stow_adopt_rollback $stow_dir/$pkg $paths
        return 1
    end

    if not stow $stow_opts -v $pkg
        echo "stow failed - rolling back" >&2
        __stow_adopt_rollback $stow_dir/$pkg $paths
        return 1
    end

    for p in $paths
        readlink ~/$p
    end
end

# Undo stow-adopt for the given paths: drop symlinks and repo copies, restore originals from .bak.
# Safe for paths that were never processed, because stow-adopt verified up front
# that neither the repo copy nor the .bak existed and that the original was no symlink.
function __stow_adopt_rollback --argument-names pkg_dir
    for p in $argv[2..-1]
        test -L ~/$p; and rm ~/$p
        rm -rf $pkg_dir/$p
        test -e ~/$p.bak; and mv ~/$p.bak ~/$p
    end
end
