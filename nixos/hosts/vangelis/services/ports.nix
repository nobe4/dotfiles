let
  ports = {
    lisail = 8000;
    lisail_errors = 8010;
    linote = 8001;
    drop = 8002;
    petit-chef = 8003;
  };

  values = builtins.attrValues ports;
  uniquePorts = builtins.attrNames (builtins.groupBy toString values);
in
assert builtins.length values == builtins.length uniquePorts;
ports
