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
  content => "# Managed by Puppet - manual changes will be reverted\nHost school\n    HostName 144.217.6.26\n    User dismaso\n    IdentityFile ~/.ssh/school\n    IdentitiesOnly yes\n\nHost *\n    IdentityFile ~/.ssh/school\n    PasswordAuthentication no\n",
  require => File["${ssh_home}/.ssh"],
}
