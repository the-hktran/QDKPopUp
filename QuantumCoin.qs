import Std.Measurement.*;
import Std.Diagnostics.*;
import Std.Canon.*;

/// Generates a random number 0-127 using 7 quantum coins
/// Each qubit in superposition represents one bit of the random number
operation GenerateRandomNumber() : Int {
    use qs = Qubit[7];
    
    // Apply Hadamard gate to all 7 qubits to create superposition
    ApplyToEach(H, qs);
    
    // Measure all qubits
    let results = MResetEachZ(qs);
    
    // Convert measurement results to integer
    // results[0] is LSB (2^0), results[6] is MSB (2^6)
    mutable value = 0;
    for i in 0..6 {
        if results[i] == One {
            set value = value + (1 <<< i);
        }
    }
    
    return value;
}

@EntryPoint()
operation Main() : Int {
    let randomNumber = GenerateRandomNumber();
    Message($"Random quantum number (0-127): {randomNumber}");
    return randomNumber;
}
