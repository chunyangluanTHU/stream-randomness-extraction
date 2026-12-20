function s = revision_parameters(nRaw, alpha, alg)
% Parameters confirmed on 2026-11-29: preserve raw entropy, subtract 126 bits.
% Circulant embeds the raw source into nEff=p-1 by deterministic zero padding.
names = {'Toeplitz', 'Circulant', 'Hayashi'};
s.algorithm = names{alg};
s.alphaRaw = alpha;
s.nRaw = nRaw;
s.k = floor(alpha * nRaw);
s.securityMarginBits = 126;
s.m = s.k - s.securityMarginBits;
assert(s.m > 0 && s.m <= nRaw, 'Invalid retained length.');
s.p = 0;
s.orderOfTwo = 0;
s.nEff = nRaw;
s.circulantTrailingZero = 0;
if alg == 2
    p = nRaw + 1;
    while true
        if isprime(p)
            divisors = unique(factor(p - 1));
            isPrimitive = true;
            for j = 1:numel(divisors)
                if modular_power(2, (p - 1) / divisors(j), p) == 1
                    isPrimitive = false;
                    break;
                end
            end
            if isPrimitive
                break;
            end
        end
        p = p + 1;
    end
    s.p = p;
    s.orderOfTwo = p - 1;
    s.nEff = p - 1;
    s.circulantTrailingZero = 1;
end
s.sourcePadding = s.nEff - nRaw;
s.q = s.nEff - s.m;
s.effectiveEntropyRate = s.k / s.nEff;
s.outputRateRaw = s.m / s.nRaw;
s.outputRateEffective = s.m / s.nEff;
if alg == 1
    s.blockSeedBits = s.nEff + s.m - 1;
    s.streamSeedBits = s.nEff + s.q - 1;
elseif alg == 2
    s.blockSeedBits = s.p;
    s.streamSeedBits = s.p;
else
    s.blockSeedBits = s.nEff - 1;
    s.streamSeedBits = s.nEff - 1;
end
% This implementation uses native FFT lengths, with no power-of-two padding.
s.blockFFTLength = s.blockSeedBits;
s.streamFFTLength = s.streamSeedBits;
s.maskBits = s.nEff;
s.maskDoubleBytes = 8 * s.nEff;
s.privatePadDoubleBytes = 8 * s.q;
s.initialStreamRandomBits = s.streamSeedBits + s.q;
s.hashingErrorBound_delta1_smoothing0 = 0.5 * sqrt(2^(s.m - s.k));
end

function value = modular_power(base, exponent, modulus)
% Integer arithmetic is exact in double at the dimensions used in this study.
value = 1;
while exponent > 0
    if mod(exponent, 2) == 1
        value = mod(value * base, modulus);
    end
    base = mod(base * base, modulus);
    exponent = floor(exponent / 2);
end
end
