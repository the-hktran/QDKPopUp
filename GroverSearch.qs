import Std.Math.*;
import Std.Measurement.*;
import Std.Canon.*;
import Std.Arrays.*;
import Std.Diagnostics.*;

/// Oracle that marks the target value (5) in the search space
/// For value 5 = 101 in binary, we apply phase flip to mark this state
operation Oracle(qs : Qubit[]) : Unit is Adj {
    // Mark the state |101⟩ (value 5)
    // qs[0] = 1, qs[1] = 0, qs[2] = 1
    
    // First, flip bits that should be 0 to convert to |111⟩
    X(qs[1]);  // Flip qubit 1 (we want it to be 1, currently 0)
    
    // Apply multi-controlled Z gate to |111⟩
    Controlled Z([qs[1], qs[2]], qs[0]);
    
    // Flip back to original
    X(qs[1]);
}

/// Diffusion operator (2|0⟩⟨0| - I) for Grover's algorithm
operation DiffusionOperator(qs : Qubit[]) : Unit {
    ApplyToEach(H, qs);
    ApplyToEach(X, qs);
    
    // Apply multi-controlled Z gate
    let n = Length(qs);
    if n > 1 {
        Controlled Z(qs[1..n-1], qs[0]);
    }
    
    ApplyToEach(X, qs);
    ApplyToEach(H, qs);
}

/// Grover's search algorithm
/// Searches for value 5 in a space of 8 items (3 qubits)
operation GroverSearch() : Int {
    use qs = Qubit[3];
    
    // Initialize superposition: apply Hadamard to all qubits
    ApplyToEach(H, qs);
    
    // Calculate number of Grover iterations
    // For 8 items searching for 1 item, optimal iterations = ⌊π/4 * √8⌋ = 2
    let iterations = 2;
    
    // Apply Grover operator (Oracle + Diffusion) the required number of times
    for _ in 0..iterations - 1 {
        Oracle(qs);
        DiffusionOperator(qs);
    }
    
    // Measure all qubits - MResetEachZ measures and resets to |0⟩
    let result = MResetEachZ(qs);
    
    // Convert measurement results to integer
    // result[0] is LSB, result[2] is MSB
    let value = 
        (if result[0] == One { 1 } else { 0 }) +
        (if result[1] == One { 2 } else { 0 }) +
        (if result[2] == One { 4 } else { 0 });
    
    return value;
}

@EntryPoint()
operation Main() : Int {
    let searchResult = GroverSearch();
    Message($"Grover's algorithm found: {searchResult}");
    return searchResult;
}
