function extract_batch(tag)
% Stream Circulant. Read contiguous unpadded raw blocks, one fresh pad per block.
maxNumCompThreads(4);
P=jsondecode(fileread('protocol.json'));
c=P.configs.(tag);
n0=c.n_raw; n=c.n; p=c.p; q=c.q; m=c.m;
assert(strcmp(c.algorithm,'Circulant') && p==c.seed_bits);
assert(n==p-1 && n-n0==30 && n0==1250158 && p==1250189);
assert(c.k==floor(c.alpha*n0) && m==c.k-126 && m==1000000 && q==n-m);
assert(c.blocks==1000 && mod(4*n0,8)==0 && mod(4*q,8)==0);
assert(isprime(p));
for d=unique(factor(p-1))
    e=(p-1)/d; a=2; z=1;
    while e>=1
        if mod(e,2), z=mod(z*a,p); end
        e=floor(e/2); a=mod(a*a,p);
    end
    assert(z~=1);
end
fprintf('%s MATLAB=%s n0=%d n=%d p=%d q=%d m=%d blocks=%d\n',tag,version,n0,n,p,q,m,c.blocks);
lut=uint8(bitget(repmat(uint8(0:255),8,1),repmat((1:8)',1,256)));
raw=fopen(fullfile('inputs',c.raw_name),'rb'); rnd=fopen('inputs/randomdata5G','rb');
assert(raw~=-1 && rnd~=-1);
assert(fseek(raw,c.raw_byte,'bof')==0 && fseek(rnd,c.seed_byte,'bof')==0);
seed=double(unpack(rnd,lut,p,1));
assert(fseek(rnd,c.pad_byte,'bof')==0);
K=2^nextpow2(p+q-1);
F=fft(seed,K); Fp=fft(seed,p);
file=fullfile('outputs',[tag '.bin']); assert(~isfile(file));
out=fopen(file,'wb'); assert(out~=-1);
weights=double(2.^(7:-1:0)); residual=0; native=0;
for first=1:4:c.blocks
    X=[unpack(raw,lut,n0,4);zeros(n-n0,4,'uint8')];
    R=unpack(rnd,lut,q,4);
    for j=1:4
        b=first+j-1;
        r=double(R(:,j));
        % W_i = sum_j r_j y_((i+j) mod p). Fold a linear product, then rotate.
        h=ifft(F.*fft(flipud(r),K),'symmetric');
        h(1:q-1)=h(1:q-1)+h(p+1:p+q-1);
        v=[h(q:p);h(1:q-2)];
        assert(numel(v)==n);
        residual=max(residual,max(abs(v-round(v))));
        assert(residual<1e-5);
        mask=uint8(mod(round(v),2));
        if b<=4 || mod(b,100)==0
            rp=[r;zeros(m+1,1)];
            alt=ifft(Fp.*fft([rp(1);flipud(rp(2:end))]),'symmetric');
            assert(max(abs(alt-round(alt)))<1e-5 && isequal(mask,uint8(mod(round(alt(1:n)),2))));
            native=native+1;
        end
        z=bitxor(X(:,j),mask);
        packed=uint8(weights*double(reshape(z(1:m),8,[])));
        assert(fwrite(out,packed,'uint8')==m/8);
    end
    if mod(first+3,100)==0
        fprintf('DONE %d of %d residual %.3g\n',first+3,c.blocks,residual);
    end
end
assert(ftell(raw)==c.raw_byte+c.blocks*n0/8);
assert(ftell(rnd)==c.random_end_exclusive && ftell(out)==c.blocks*m/8 && native==14);
fclose(raw);fclose(rnd);fclose(out);
fprintf('EXTRACTION_COMPLETE %s native_p_checks=%d residual=%.12g\n',tag,native,residual);
end
function v=unpack(fid,lut,L,B)
a=fread(fid,ceil(B*L/8),'*uint8');
assert(numel(a)==ceil(B*L/8));
z=lut(:,double(a)+1);
v=reshape(z(1:B*L),L,B);
end
