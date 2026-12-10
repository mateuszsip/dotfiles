-- sshfs.nvim: mounts hosts from ~/.ssh/config via sshfs so remote files
-- feel local (browse with oil/snacks, live-grep over SSH, SSH terminals).
-- Auth is asked once per host via a ControlMaster socket and reused for
-- mounts, searches and terminals.
--
-- Requires the sshfs binary: sudo pacman -S sshfs
--
-- The plugin's default prefix is <leader>m, which is the markdown group
-- here, so all maps live under <leader>S (capital S, free in this config):
--   <leader>Sm mount a host,      <leader>Su unmount,  <leader>SU unmount all
--   <leader>Se explore mount,    <leader>Sd change dir, <leader>So run command
--   <leader>Sc edit ssh config,  <leader>Sr reload config
--   <leader>Sf find files,       <leader>Sg grep files
--   <leader>SF live find,       <leader>SG live grep (stream over SSH)
--   <leader>St SSH terminal
-- Commands mirror the maps: :SSHConnect [host], :SSHDisconnect, :SSHFiles, ...
return {
  "uhs-robert/sshfs.nvim",
  opts = {
    lead_prefix = "<leader>S",
    -- Everything else stays at plugin defaults:
    --   mounts land under ~/mnt/<hostname> and auto-unmount on exit
    --   ControlMaster sockets in ~/.ssh/sockets (created with 0700)
    --   file picker auto-detects snacks; live find/grep stream rg/find over SSH
  },
}
