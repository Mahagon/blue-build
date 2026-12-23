# Short names for the zvoove tools, same as the bash aliases in
# /etc/profile.d/helmfile-aliases.sh and terraform-functions.sh.
if status is-interactive
    abbr -a ha helmfile-run apply
    abbr -a hs helmfile-run sync
    abbr -a hd helmfile-run diff
    abbr -a ht helmfile-run template
    abbr -a hdestroy helmfile-run destroy
    abbr -a tfawsplan tfaws-run plan
    abbr -a tfawsapply tfaws-run apply
end
