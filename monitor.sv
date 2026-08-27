class monitor;
    virtual apb_if vif;
    mailbox #(apb_item) output_mbx;

    function new(virtual apb_if vif, mailbox #(apb_item) output_mbx);
        this.vif = vif;
        this.output_mbx = output_mbx;
    endfunction

    task run();
        apb_item item;
        forever begin
            @(posedge vif.PCLK);
            if (vif.PSEL && vif.PENABLE && vif.PREADY) begin
                item = new();
                item.write = vif.PWRITE;
                item.address = vif.PADDR;
                if (vif.PWRITE) begin
                    item.data = vif.PWDATA;
                end else begin
                    item.read_data = vif.PRDATA;
                end
                output_mbx.put(item);
            end
        end
    endtask
endclass
