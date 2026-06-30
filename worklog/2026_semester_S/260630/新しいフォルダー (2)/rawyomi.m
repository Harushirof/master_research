fid=fopen("R_000.RAW",'r');
a=fread(fid,[1 161939456],"int32");
fclose(fid)
aa=a(1:2:end);
