# Enforces the SSH client configuration: use ~/.ssh/school and refuse password authentication

$ssh_user = $facts['identity']['user']
$ssh_home = $ssh_user ? {
  'root'  => '/root',
  default => "/home/${ssh_user}",
}

file { "${ssh_home}/.ssh":
  ensure => directory,
  owner  => $ssh_user,
  mode   => '0700',
}

file { "${ssh_home}/.ssh/config":
  ensure  => file,
  owner   => $ssh_user,
  mode    => '0600',
  content => "# Managed by Puppet - manual changes will be reverted\nHost *\n    IdentityFile ~/.ssh/school\n    PasswordAuthentication no\n",
  require => File["${ssh_home}/.ssh"],
}
