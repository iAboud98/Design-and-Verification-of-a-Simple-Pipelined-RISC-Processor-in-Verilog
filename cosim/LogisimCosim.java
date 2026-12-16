// LogisimCosim: runs Datapath.circ in Logisim's own simulator (headless) and
// writes a per-cycle trace in the same format as testbench/tb_Processor.v.
//
// usage: java -cp logisim.jar:<dir> LogisimCosim <prepared.circ> <DataFile.dat> <cycles> <trace.txt>
import com.cburch.logisim.circuit.*;
import com.cburch.logisim.comp.Component;
import com.cburch.logisim.data.*;
import com.cburch.logisim.file.*;
import com.cburch.logisim.instance.StdAttr;
import com.cburch.logisim.proj.Project;
import java.io.*;
import java.lang.reflect.Method;
import java.nio.file.*;
import java.util.*;

public class LogisimCosim {
    static CircuitState main;
    static Circuit mainCirc;

    static Component find(Circuit c, String factory, String label) {
        for (Component comp : c.getNonWires()) {
            if (!comp.getFactory().getName().equals(factory)) continue;
            if (label == null) return comp;
            String l = comp.getAttributeSet().getValue(StdAttr.LABEL);
            if (label.equals(l)) return comp;
        }
        throw new RuntimeException("not found: " + factory + " " + label);
    }

    static Location tunnel(String label) {
        for (Component comp : mainCirc.getNonWires())
            if (comp.getFactory().getName().equals("Tunnel")
                    && label.equals(comp.getAttributeSet().getValue(StdAttr.LABEL)))
                return comp.getLocation();
        throw new RuntimeException("no tunnel " + label);
    }

    static String hex(Value v) {
        return v.isFullyDefined() ? String.format("%08x", v.toIntValue()) : "X";
    }

    static String bit(Value v) {
        return v == Value.TRUE ? "1" : v == Value.FALSE ? "0" : "x";
    }

    public static void main(String[] args) throws Exception {
        File circ = new File(args[0]);
        int cycles = Integer.parseInt(args[2]);
        PrintWriter out = new PrintWriter(new FileWriter(args[3]));

        LogisimFile file = new Loader(null).openLogisimFile(circ);
        Project proj = new Project(file);
        mainCirc = file.getMainCircuit();
        main = new CircuitState(proj, mainCirc);
        Propagator prop = main.getPropagator();
        prop.propagate();

        // ---- preload data memory (Logisim RAM starts empty)
        Component memComp = find(mainCirc, "Memory", null);
        CircuitState memState = (CircuitState) main.getData(memComp);
        Component ram = find(memState.getCircuit(), "RAM", null);
        Object ramData = memState.getData(ram);
        Method getContents = ramData.getClass().getSuperclass().getDeclaredMethod("getContents");
        getContents.setAccessible(true);
        Object contents = getContents.invoke(ramData);
        Method set = contents.getClass().getMethod("set", long.class, int.class);
        set.setAccessible(true);
        List<String> data = new ArrayList<>();
        for (String tok : new String(Files.readAllBytes(Paths.get(args[1]))).split("\\s+"))
            if (!tok.isEmpty()) data.add(tok);
        for (int i = 0; i < data.size(); i++)
            set.invoke(contents, (long) i, (int) Long.parseLong(data.get(i), 16));
        prop.propagate();

        // ---- probe points
        Component rfComp = find(mainCirc, "Register File", null);
        CircuitState rf = (CircuitState) main.getData(rfComp);
        Location[] regs = new Location[15];
        for (int i = 0; i < 15; i++)
            regs[i] = find(rf.getCircuit(), "Register", "R" + i).getEnds().get(0).getLocation();
        Component ifid = find(mainCirc, "IF/ID", null);
        Component exmem = find(mainCirc, "EX/MEM", null);
        Location irLoc = ifid.getEnds().get(5).getLocation();       // IF/ID instruction out
        Location memWLoc = exmem.getEnds().get(12).getLocation();   // MemWrite (MEM stage)
        Location busBLoc = exmem.getEnds().get(11).getLocation();   // BusB (MEM stage)
        Location resLoc = exmem.getEnds().get(16).getLocation();    // ALU result (MEM stage)
        Location pc = tunnel("PC"), stall = tunnel("Stall"), kill = tunnel("kill"),
                 delay = tunnel("Delay"), second = tunnel("2ndCycle"), clk = tunnel("Clock");

        int cycle = 0;
        sample(out, cycle, rf, regs, irLoc, memWLoc, busBLoc, resLoc, pc, stall, kill, delay, second);
        Value prev = main.getValue(clk);
        int guard = 0;
        while (cycle < cycles && guard++ < cycles * 10) {
            prop.tick();
            prop.propagate();
            if (prop.isOscillating()) throw new RuntimeException("oscillation at cycle " + cycle);
            Value now = main.getValue(clk);
            if (prev == Value.TRUE && now == Value.FALSE) {   // after the falling edge
                cycle++;
                sample(out, cycle, rf, regs, irLoc, memWLoc, busBLoc, resLoc, pc, stall, kill, delay, second);
            }
            prev = now;
        }
        out.close();
        System.exit(0);
    }

    static void sample(PrintWriter out, int cycle, CircuitState rf, Location[] regs, Location ir,
                       Location memW, Location busB, Location res, Location pc, Location stall,
                       Location kill, Location delay, Location second) {
        StringBuilder sb = new StringBuilder();
        sb.append(cycle).append(" PC=").append(hex(main.getValue(pc)))
          .append(" IR=").append(hex(main.getValue(ir)))
          .append(" S=").append(bit(main.getValue(stall)))
          .append(" K=").append(bit(main.getValue(kill)))
          .append(" D=").append(bit(main.getValue(delay)))
          .append(" C2=").append(bit(main.getValue(second)));
        for (int i = 0; i < 15; i++) sb.append(" R").append(i).append("=").append(hex(rf.getValue(regs[i])));
        if (main.getValue(memW) == Value.TRUE)
            sb.append(" MW[").append(hex(main.getValue(res))).append("]=").append(hex(main.getValue(busB)));
        out.println(sb);
    }
}
