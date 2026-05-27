import Std.Measurement.*;
import Std.Diagnostics.*;
import Std.Canon.*;
import Std.Arrays.*;

/// Task Scheduler using Grover's Algorithm
/// 
/// Constraints:
/// - Task 0: Must happen in morning (00)
/// - Task 1 and 2: Cannot happen at the same time
/// 
/// Encoding: 2 qubits per task = 6 qubits total
/// Time slots: 00=morning, 01=afternoon, 10=evening, 11=night
/// Bit layout: [Task0_q0, Task0_q1, Task1_q0, Task1_q1, Task2_q0, Task2_q1]

/// Oracle that marks valid schedules
/// Valid schedule: Task 0 in morning (00) AND Task 1 ≠ Task 2
operation ScheduleOracle(qs : Qubit[]) : Unit is Adj {
    // Setup constraints
    // Constraint 1: Task 0 (qs[0], qs[1]) = 00 (morning)
    X(qs[0]);
    X(qs[1]);
    // Now if Task 0 was 00, both qs[0] and qs[1] are 1
    
    // Constraint 2: Task 1 (qs[2], qs[3]) ≠ Task 2 (qs[4], qs[5])
    // Compute bit-wise differences using CNOT
    CNOT(qs[2], qs[4]);  // qs[4] = qs[2] XOR qs[4]
    CNOT(qs[3], qs[5]);  // qs[5] = qs[3] XOR qs[5]
    
    // After CNOTs:
    // - If tasks equal: both qs[4] and qs[5] are 0
    // - If tasks differ: at least one of qs[4], qs[5] is 1
    
    // Mark ALL valid states where both constraints are satisfied
    // Valid = (Task0==00) AND (Task1≠Task2)
    
    // Case 1: qs[4]=1 (first bit position differs, any value for qs[5])
    Controlled Z([qs[0], qs[1], qs[4]], qs[2]);
    
    // Case 2: qs[4]=0 AND qs[5]=1 (first bit same, second bit differs)
    X(qs[4]);  // Flip to check qs[4]=0
    Controlled Z([qs[0], qs[1], qs[4], qs[5]], qs[3]);
    X(qs[4]);  // Flip back
    
    // Undo CNOTs
    CNOT(qs[3], qs[5]);
    CNOT(qs[2], qs[4]);
    
    // Undo X gates on Task 0
    X(qs[1]);
    X(qs[0]);
}

/// Diffusion operator for Grover's algorithm
operation DiffusionOperator(qs : Qubit[]) : Unit {
    ApplyToEach(H, qs);
    ApplyToEach(X, qs);
    
    // Multi-controlled Z
    let n = Length(qs);
    if n > 1 {
        Controlled Z(qs[1..n-1], qs[0]);
    }
    
    ApplyToEach(X, qs);
    ApplyToEach(H, qs);
}

/// Schedules tasks using Grover's algorithm
operation ScheduleTasks() : Int[] {
    use qs = Qubit[6];
    
    // Initialize superposition
    ApplyToEach(H, qs);
    
    // Grover iterations: use 3-4 iterations for better results
    let iterations = 3;
    
    for _ in 0..iterations - 1 {
        ScheduleOracle(qs);
        DiffusionOperator(qs);
    }
    
    // Measure all qubits
    let results = MResetEachZ(qs);
    
    // Convert to schedule array [Task0_slot, Task1_slot, Task2_slot]
    let task0_slot = 
        (if results[0] == One { 1 } else { 0 }) +
        (if results[1] == One { 2 } else { 0 });
    let task1_slot = 
        (if results[2] == One { 1 } else { 0 }) +
        (if results[3] == One { 2 } else { 0 });
    let task2_slot = 
        (if results[4] == One { 1 } else { 0 }) +
        (if results[5] == One { 2 } else { 0 });
    
    return [task0_slot, task1_slot, task2_slot];
}

@EntryPoint()
operation Main() : Int[] {
    let schedule = ScheduleTasks();
    let slots = ["morning", "afternoon", "evening", "night"];
    
    // Validate constraints
    let task0Valid = schedule[0] == 0;
    let tasksUnequal = schedule[1] != schedule[2];
    let allValid = task0Valid and tasksUnequal;
    
    Message($"=== Task Schedule ===");
    Message($"Task 0 scheduled at: {slots[schedule[0]]} (must be morning: {task0Valid})");
    Message($"Task 1 scheduled at: {slots[schedule[1]]}");
    Message($"Task 2 scheduled at: {slots[schedule[2]]} (must differ from Task 1: {tasksUnequal})");
    Message($"All constraints satisfied: {allValid}");
    
    return schedule;
}
