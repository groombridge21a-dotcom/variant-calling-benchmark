REF = "ref/chr20.fa"

rule align:
    input:
        ref = REF,
        r1 = "data/sim9x_1.fq",
        r2 = "data/sim9x_2.fq"
    output:
        "data/sm_sim9x.sorted.bam"
    threads: 4
    shell:
        "bwa mem -t {threads} {input.ref} {input.r1} {input.r2} | samtools sort -@ 2 -o {output}"
rule call:
    input:
         ref = REF,
         bam = "data/sm_sim9x.sorted.bam"
    output:
        "data/sm_sim9x.vcf"
    shell:
        "bcftools mpileup -f {input.ref} {input.bam} | bcftools call -mv -Ov -o {output}"

rule truth:
    input:
        "data/sim9x-truth.txt"
    output:
        "data/sm_truth9x.vcf"
    shell:
        r"""
        printf '##fileformat=VCFv4.2\n##contig=<ID=chr20,length=64444167>\n#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\n' > {output}
        awk 'BEGIN{{OFS="\t"; m["M"]="AC"; m["R"]="AG"; m["W"]="AT"; m["S"]="CG"; m["Y"]="CT"; m["K"]="GT"}} length($3)==1 && length($4)==1 {{ alt=$4; if ($4 in m) {{ alt=m[$4]; gsub($3,"",alt) }} if (length(alt)==1) print $1,$2,".",$3,alt,".","PASS","." }}' {input} >> {output}
        """
