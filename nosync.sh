nosync() {
  local key='com.apple.fileprovider.ignore#P'

  # 0 参数：在当前目录递归查找 node_modules 和 .git
  # 有参数：把参数当作“要处理的目录名或路径”
  local targets=()

  if [[ $# -eq 0 ]]; then
    # 找到当前目录下所有 node_modules 和 .git（不进入这些目录内部继续找，避免爆炸）
    while IFS= read -r -d '' d; do targets+=("$d"); done < <(
      find . -type d \( -name node_modules -o -name .git \) -prune -print0 2>/dev/null
    )
  else
    # 如果传的是名字（node_modules/.git），也按“在当前目录递归找这个名字”处理
    # 如果传的是路径且存在目录，就直接处理该目录
    for arg in "$@"; do
      if [[ -d "$arg" ]]; then
        targets+=("$arg")
      else
        while IFS= read -r -d '' d; do targets+=("$d"); done < <(
          find . -type d -name "$arg" -prune -print0 2>/dev/null
        )
      fi
    done
  fi

  # 去重（防止重复加入）
  local uniq_targets=()
  local t
  for t in "${targets[@]}"; do
    local seen=0 u
    for u in "${uniq_targets[@]}"; do [[ "$u" == "$t" ]] && { seen=1; break; }; done
    [[ $seen -eq 0 ]] && uniq_targets+=("$t")
  done

  if [[ ${#uniq_targets[@]} -eq 0 ]]; then
    echo "no targets found."
    return 0
  fi

  # 对每个目标目录：把它及其所有子目录写 xattr，但只输出一条汇总信息
  local root
  for root in "${uniq_targets[@]}"; do
    if [[ ! -d "$root" ]]; then
      echo "skip (not an existing dir): $root"
      continue
    fi

    # 如果 root 已经有标记，认为“already”（仍然可以选择是否继续对子目录补齐；这里选择继续补齐更稳）
    local root_already=0
    xattr -p "$key" "$root" >/dev/null 2>&1 && root_already=1

    local total=0 ok=0 fail=0
    while IFS= read -r -d '' d; do
      ((total++))

      # 已有标记就不重复写（算 ok）
      if xattr -p "$key" "$d" >/dev/null 2>&1; then
        ((ok++))
        continue
      fi

      if xattr -w "$key" 1 "$d" >/dev/null 2>&1; then
        ((ok++))
      else
        ((fail++))
      fi
    done < <(find "$root" -type d -print0 2>/dev/null)

    if [[ $fail -eq 0 ]]; then
      if [[ $root_already -eq 1 ]]; then
        echo "already: $root  (dirs: $total, ok: $ok)"
      else
        echo "ok: $root  (dirs: $total, ok: $ok)"
      fi
    else
      echo "fail: $root  (dirs: $total, ok: $ok, fail: $fail)"
    fi
  done
}
