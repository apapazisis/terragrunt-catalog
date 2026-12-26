terraform {
  source = "../..//modules/lambda"
}

inputs = {
  name        = values.name
  source_file = values.source_file
  output_path = values.output_path
}