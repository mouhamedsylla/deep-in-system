Vagrant.configure("2") do |config|
  config.vm.box = "deep-in-system"
  
  config.vm.hostname = "mouhamsylla-host"
  config.vm.network "private_network", ip: "192.168.56.100"

  config.ssh.username = "ahmed"
  config.ssh.host = "192.168.56.100"
  config.ssh.private_key_path = ["~/.ssh/id_rsa"]
  config.ssh.port = 2222 

end