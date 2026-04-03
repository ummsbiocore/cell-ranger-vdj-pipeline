$HOSTNAME = ""
params.outdir = 'results'  


if (!params.reads){params.reads = ""} 
if (!params.mate){params.mate = ""} 
if (!params.reference){params.reference = ""} 

if (params.reads){
Channel
	.fromFilePairs( params.reads,checkExists:true , size: params.mate == "single" ? 1 : params.mate == "pair" ? 2 : params.mate == "triple" ? 3 : params.mate == "quadruple" ? 4 : -1 ) 
	.set{g_17_1_g_21}
 (g_17_0_g_27) = [g_17_1_g_21]
 } else {  
	g_17_1_g_21 = Channel.empty()
	g_17_0_g_27 = Channel.empty()
 }

Channel.value(params.mate).set{g_18_0_g_21}
(g_18_1_g_27) = [g_18_0_g_21]
g_26_2_g_27 = file(params.reference, type: 'any')


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process FastQC {

input:
 val mate
 tuple val(name), file(reads)

output:
 path '*.{html,zip}'  ,emit:g_21_FastQCout04_g_22 

when:
(params.run_FastQC && (params.run_FastQC == "yes"))

script:
"""
fastqc ${reads} 
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 12
}
//* platform
//* platform
//* autofill

process MultiQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /multiqc_report.html$/) "MultiQC/$filename"}
input:
 path "fastqc/*"

output:
 path "multiqc_report.html" ,optional:true  ,emit:g_22_outputHTML00 

container 'quay.io/biocontainers/multiqc:1.21--pyhdfd78af_0'

script:
multiqc_parameters = params.MultiQC.multiqc_parameters
"""
multiqc ${multiqc_parameters}  -d -dd 2 .
"""

}

//* params.reference =  ""  //*  @input 


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 16
    $MEMORY = 120
}
//* platform
//* platform
//* autofill

process Cell_Ranger_VDJ {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${name}_outs$/) "cellranger_vdj/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${name}_web_summary.html$/) "vdj_web_summary/$filename"}
input:
 tuple val(name), file(reads)
 val mate
 path reference

output:
 path "${name}_outs"  ,emit:g_27_outputDir00 
 path "${name}_web_summary.html"  ,emit:g_27_outputHTML11 

when:
params.run_Cell_Ranger_VDJ == "yes"

script:
sample = name
nameAll = reads.toString()
nameArray = nameAll.split(' ')
if (mate == "pair"){
    read1 = nameArray[0]
    read2 = nameArray[1]
    if (nameAll.contains('.gz')) {
        runGzip = ''
    } else {
        read1 = read1 + ".gz"
        read2 = read2 + ".gz"
        runGzip = "ls * | xargs -i echo gzip -f {} | sh"
    }
    mvReads = "mv " +read1 +" reads/"+ name + "_S1_L001_R1_001.fastq.gz && mv " +read2 +" reads/"+ name + "_S1_L001_R2_001.fastq.gz"  
} 

script:
runID = params.Cell_Ranger_VDJ.runID
runName = (runID.toString() != "") ? "${runID}" : "${name}"
maxMemory = task.memory

"""
$runGzip
mkdir reads
$mvReads
maxMemory=\$(echo "$maxMemory" | sed 's/ GB\$//')

cellranger vdj  --localcores=${task.cpus} --localmem=\${maxMemory} --id=${runName} \
                        --sample=$name \
                        --reference=${reference} \
                        --fastqs=reads 

mv ${runName}/outs ${name}_outs
rm -rf ${runName}
cp ${name}_outs/web_summary.html ${name}_web_summary.html
"""

}


workflow {


FastQC(g_18_0_g_21,g_17_1_g_21)
g_21_FastQCout04_g_22 = FastQC.out.g_21_FastQCout04_g_22


MultiQC(g_21_FastQCout04_g_22.flatten().toList())
g_22_outputHTML00 = MultiQC.out.g_22_outputHTML00


Cell_Ranger_VDJ(g_17_0_g_27,g_18_1_g_27,g_26_2_g_27)
g_27_outputDir00 = Cell_Ranger_VDJ.out.g_27_outputDir00
g_27_outputHTML11 = Cell_Ranger_VDJ.out.g_27_outputHTML11


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
