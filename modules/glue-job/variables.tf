variable "nombre_job"           { 
    type = string 
}
variable "arn_rol"              { 
    type = string 
}
variable "bucket_scripts"       { 
    type = string 
}
variable "ruta_local_script"    { 
    type = string 
} # ej: "${path.root}/../../scripts/glue/etl_campanias.py"
variable "clave_s3_script"      { 
    type = string 
} # ej: "glue/etl_campanias.py"
variable "version_glue"         { 
    type = string 
    default = "4.0" 
}
variable "tipo_worker"          { 
    type = string 
    default = "G.1X" 
}
variable "numero_workers"       { 
    type = number 
    default = 2 
}
variable "argumentos_predeterminados" { 
    type = map(string) 
    default = {} 
}
variable "etiquetas"            { 
    type = map(string) 
    default = {} 
}
