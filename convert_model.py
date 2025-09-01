import tensorflow as tf
import os
import sys

def convert_h5_to_tflite(h5_path, tflite_path):
    """
    Convert a Keras H5 model to TensorFlow Lite format
    
    Args:
        h5_path: Path to the H5 model file
        tflite_path: Output path for the TFLite model
    """
    print(f"Loading model from {h5_path}...")
    model = tf.keras.models.load_model(h5_path)
    
    print("Converting model to TFLite format with quantization...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.target_spec.supported_ops = [
        tf.lite.OpsSet.TFLITE_BUILTINS,  # Enable TensorFlow Lite ops
        tf.lite.OpsSet.SELECT_TF_OPS      # Enable TensorFlow ops
    ]
    
    # Apply full integer quantization for smallest size
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_types = [tf.int8]
    
    # Apply additional optimizations for size reduction
    converter.experimental_new_converter = True
    converter.experimental_new_quantizer = True
    
    # Set representative dataset for quantization
    def representative_dataset_gen():
        # Generate sample input data for calibration
        for _ in range(100):
            # Use random data of the right shape for calibration
            sample_input = tf.random.normal((1, 224, 224, 1))
            yield [sample_input]
    
    converter.representative_dataset = representative_dataset_gen
    
    tflite_model = converter.convert()
    
    print(f"Saving quantized TFLite model to {tflite_path}...")
    os.makedirs(os.path.dirname(tflite_path), exist_ok=True)
    with open(tflite_path, 'wb') as f:
        f.write(tflite_model)
    
    print("Conversion completed successfully!")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python convert_model.py <h5_model_path> <tflite_output_path>")
        print("Example: python convert_model.py model/Model.h5 assets/model/model.tflite")
        sys.exit(1)
    
    h5_path = sys.argv[1]
    tflite_path = sys.argv[2]
    
    if not os.path.exists(h5_path):
        print(f"Error: The H5 model file {h5_path} does not exist.")
        sys.exit(1)
    
    try:
        convert_h5_to_tflite(h5_path, tflite_path)
    except Exception as e:
        print(f"Error during conversion: {e}")
        sys.exit(1)