function extract_batch(tag)
% Produce one exact 1,000,000-bit STS stream per source block.
maxNumCompThreads(1);
P=jsondecode(fileread('protocol.json'));
c=P.configs.(tag);
n=c.n; m=c.m; q=c.q; L=c.seed_bits;
assert(m==floor(n*c.alpha)-126 && m==1000000 && q==n-m);
assert(strcmp(c.algorithm,'Toeplitz') || strcmp(c.algorithm,'Hayashi'));
fprintf('%s MATLAB=%s n=%d q=%d L=%d m=%d blocks=%d\n',tag,version,n,q,L,m,c.blocks);
lut=uint8(bitget(repmat(uint8(0:255),8,1),repmat((1:8)',1,256)));
raw=fopen(fullfile('inputs',c.raw_name),'rb'); rnd=fopen('inputs/randomdata5G','rb');
assert(raw~=-1 && rnd~=-1);
assert(fseek(raw,c.raw_byte,'bof')==0 && fseek(rnd,c.seed_byte,'bof')==0);
seed=unpack(rnd,lut,L,1);
assert(fseek(rnd,c.pad_byte,'bof')==0);
toe=strcmp(c.algorithm,'Toeplitz');
if toe
    assert(L==n+q-1);
else
    assert(L==n-1);
end
% Linear convolution; fold the tail for the standard circulant embedding.
K=2^nextpow2(L+q-1);
F=fft(double(seed),K);
file=fullfile('outputs',[tag '.bin']);
assert(~isfile(file));
out=fopen(file,'wb'); assert(out~=-1);
weights=double(2.^(7:-1:0));
residual=0;
for first=1:4:c.blocks
    B=min(4,c.blocks-first+1);
    X=unpack(raw,lut,n,B);
    R=unpack(rnd,lut,q,B);
    for j=1:B
        conv=ifft(F.*fft(double(R(:,j)),K),'symmetric');
        if toe
            z=conv(1:m);
            z(1:q-1)=z(1:q-1)+conv(L+1:L+q-1);
        else
            z=conv(q:L);
        end
        residual=max(residual,max(abs(z-round(z))));
        assert(residual<1e-5);
        y=bitxor(X(1:m,j),uint8(mod(round(z),2)));
        packed=uint8(weights*double(reshape(y,8,[])));
        assert(fwrite(out,packed,'uint8')==m/8);
    end
    if mod(first+B-1,100)==0 || first+B-1==c.blocks
        fprintf('DONE %d of %d residual %.3g\n',first+B-1,c.blocks,residual);
    end
end
assert(ftell(raw)==c.raw_byte+ceil(c.blocks*n/8));
assert(ftell(rnd)==c.pad_byte+ceil(c.blocks*q/8));
assert(ftell(out)==c.blocks*m/8);
fclose(raw);fclose(rnd);fclose(out);
fprintf('EXTRACTION_COMPLETE %s residual=%.12g\n',tag,residual);
end
function v=unpack(fid,lut,L,B)
a=fread(fid,ceil(B*L/8),'*uint8');
assert(numel(a)==ceil(B*L/8));
z=lut(:,double(a)+1);
v=reshape(z(1:B*L),L,B);
end
