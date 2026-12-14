`timescale 1 ns / 1 ns

module pe_array_row_tb
#(
	parameter int PERIOD = 10,
	parameter int TIMEOUT = 10000,

	parameter logic BUBBLE = 1'b1,
	parameter int IACT_DLY   = 20,
	parameter int WEIGHT_DLY = 60,

	parameter int ID = 2,
	parameter int ROW_PE_CNT = 4,

	parameter int DWIDTH = 16,

	parameter int IFMAP_HEIGHT = 14,
	parameter int IFMAP_WIDTH  = 14,
	parameter int IACT_ROW_ID_WIDTH = $clog2( IFMAP_HEIGHT ) + 1,
	parameter int IACT_COL_ID_WIDTH = $clog2( IFMAP_WIDTH  ) + 1,
	parameter int IACT_PKT_WIDTH = IACT_ROW_ID_WIDTH + IACT_COL_ID_WIDTH + DWIDTH,

	parameter int FILTER_HEIGHT = 2,
	parameter int FILTER_WIDTH  = 2,
	parameter int WEIGHT_ROW_ID_WIDTH = $clog2( FILTER_HEIGHT ) + 1,
	parameter int WEIGHT_COL_ID_WIDTH = $clog2( FILTER_WIDTH  ) + 1,
	parameter int WEIGHT_PKT_WIDTH = WEIGHT_ROW_ID_WIDTH + WEIGHT_COL_ID_WIDTH + DWIDTH,

	parameter int OFMAP_HEIGHT = IFMAP_HEIGHT - FILTER_HEIGHT + 1,
	parameter int OFMAP_WIDTH  = IFMAP_WIDTH  - FILTER_WIDTH  + 1,
	parameter int PSUM_ROW_ID_WIDTH = $clog2( OFMAP_HEIGHT ) + 1,
	parameter int PSUM_COL_ID_WIDTH = $clog2( OFMAP_WIDTH  ) + 1,
	parameter int PSUM_PKT_WIDTH = PSUM_ROW_ID_WIDTH + PSUM_COL_ID_WIDTH + DWIDTH,

	parameter int IACT_SPAD_SIZE   = ( 1 << IACT_COL_ID_WIDTH ),
	parameter int WEIGHT_SPAD_SIZE = ( 1 << WEIGHT_COL_ID_WIDTH ),
	parameter int PSUM_SPAD_SIZE   = ( 1 << PSUM_COL_ID_WIDTH )
)
();
	localparam int TOTAL_ACTIVE_PE_CNT = IFMAP_HEIGHT - FILTER_HEIGHT + 1;

	localparam int IFMAP_OFMAP_ROW_ID_BASE = ID * ROW_PE_CNT;

	localparam int _FINALROW_ACTIVE_PE_CNT = ( TOTAL_ACTIVE_PE_CNT % ROW_PE_CNT );

	localparam int FINALROW_ACTIVE_PE_CNT = 
		(  _FINALROW_ACTIVE_PE_CNT == 0 )
		? ROW_PE_CNT : _FINALROW_ACTIVE_PE_CNT;

	localparam int ROW_ACTIVE_PE_CNT = 
		TOTAL_ACTIVE_PE_CNT - ( ID * ROW_PE_CNT ) > ROW_PE_CNT
		? ROW_PE_CNT : FINALROW_ACTIVE_PE_CNT;

	logic clk;
	logic rst;

	/* Configured at init */
	logic cfg_valid;
	logic [ IACT_COL_ID_WIDTH  -1:0 ] cfg_max_ifmap_col_id;
	logic [ WEIGHT_COL_ID_WIDTH-1:0 ] cfg_max_filter_col_id;
	logic [ PSUM_COL_ID_WIDTH  -1:0 ] cfg_max_ofmap_col_id;
	logic [ WEIGHT_ROW_ID_WIDTH-1:0 ] cfg_max_filter_row_id;

	logic iact_valid = 1'b0;
	logic [ DWIDTH-1:0 ] iact = 'h0;
	logic [ IACT_PKT_WIDTH-1:0 ] iact_pkt = 'h0;
	logic dut_iact_ready;

	logic weight_valid = 1'b0;
	logic [ DWIDTH-1:0 ] weight = 'h0;
	logic [ WEIGHT_PKT_WIDTH-1:0 ] weight_pkt = 'h0;
	logic dut_weight_ready;

	logic psum_rd_en = 1'b0;
	logic [ PSUM_ROW_ID_WIDTH-1:0 ] psum_rd_row_id = 'h0;
	logic [ PSUM_COL_ID_WIDTH-1:0 ] psum_rd_col_id = 'h0;

	logic psum_ready = 1'b0;
	logic dut_psum_valid;
	logic [ PSUM_PKT_WIDTH-1:0 ] dut_psum_pkt;
	logic [ PSUM_ROW_ID_WIDTH-1:0 ] dut_psum_row_id;
	logic [ PSUM_COL_ID_WIDTH-1:0 ] dut_psum_col_id;
	logic [ DWIDTH-1:0 ] dut_psum;

	logic [ IFMAP_HEIGHT -1:0 ] [ IFMAP_WIDTH -1:0 ] [ DWIDTH-1:0 ] ifmap;
	logic [ FILTER_HEIGHT-1:0 ] [ FILTER_WIDTH-1:0 ] [ DWIDTH-1:0 ] filter;

	logic [ IACT_ROW_ID_WIDTH-1:0 ]   iact_row_id;
	logic [ IACT_COL_ID_WIDTH-1:0 ]   iact_col_id;
	logic [ WEIGHT_ROW_ID_WIDTH-1:0 ] weight_row_id;
	logic [ WEIGHT_COL_ID_WIDTH-1:0 ] weight_col_id;

	pe_array_row #(
		.ID					( ID ),
		.ROW_PE_CNT			( ROW_PE_CNT ),
		.DWIDTH				( DWIDTH ),
		.WEIGHT_ROW_ID_WIDTH( WEIGHT_ROW_ID_WIDTH ),
		.WEIGHT_COL_ID_WIDTH( WEIGHT_COL_ID_WIDTH ),
		.WEIGHT_PKT_WIDTH	( WEIGHT_PKT_WIDTH ),
		.IACT_ROW_ID_WIDTH	( IACT_ROW_ID_WIDTH ),
		.IACT_COL_ID_WIDTH	( IACT_COL_ID_WIDTH ),
		.IACT_PKT_WIDTH		( IACT_PKT_WIDTH ),
		.PSUM_ROW_ID_WIDTH	( PSUM_ROW_ID_WIDTH ),
		.PSUM_COL_ID_WIDTH	( PSUM_COL_ID_WIDTH ),
		.PSUM_PKT_WIDTH		( PSUM_PKT_WIDTH ),
		.IACT_SPAD_SIZE		( IACT_SPAD_SIZE ),
		.WEIGHT_SPAD_SIZE	( WEIGHT_SPAD_SIZE ),
		.PSUM_SPAD_SIZE		( PSUM_SPAD_SIZE )
	) dut (
		.clk					( clk ),
		.rst					( rst ),

		.i_psum_rd_en			( psum_rd_en ),

		.i_cfg_valid			( cfg_valid ),
		.i_cfg_max_ifmap_col_id	( cfg_max_ifmap_col_id ),
		.i_cfg_max_filter_col_id( cfg_max_filter_col_id ),
		.i_cfg_max_ofmap_col_id	( cfg_max_ofmap_col_id ),
		.i_cfg_max_filter_row_id( cfg_max_filter_row_id ),

		.i_iact_valid			( iact_valid ),
		.i_iact_pkt				( iact_pkt ),
		.o_iact_ready			( dut_iact_ready ),

		.i_weight_valid			( weight_valid ),
		.i_weight_pkt			( weight_pkt ),
		.o_weight_ready			( dut_weight_ready ),

		.i_psum_row_id			( psum_rd_row_id ),
		.i_psum_col_id			( psum_rd_col_id ),

		.i_psum_ready			( psum_ready ),
		.o_psum_valid			( dut_psum_valid ),
		.o_psum_pkt				( dut_psum_pkt )
	);

	assign cfg_max_ifmap_col_id  = IFMAP_WIDTH   - 1;
	assign cfg_max_filter_col_id = FILTER_WIDTH  - 1;
	assign cfg_max_ofmap_col_id  = OFMAP_WIDTH   - 1;
	assign cfg_max_filter_row_id = FILTER_HEIGHT - 1;

	assign { dut_psum_row_id, dut_psum_col_id, dut_psum } = dut_psum_pkt;

	initial
	begin
		$display( "=========================================" );
		$display( "PE array row test: ID=%0d, ROW_PE_CNT=%0d ( %s )",
			ID, ROW_PE_CNT, BUBBLE ? "BUBBLE" : "NO_BUBBLE" );
		$display( "IFMAP=%0dx%0d, FILTER=%0dx%0d, OFMAP=%0dx%0d",
			IFMAP_HEIGHT, IFMAP_WIDTH, FILTER_HEIGHT, FILTER_WIDTH, OFMAP_HEIGHT, OFMAP_WIDTH );
		$display( "=========================================" );
	end

	initial
	begin: proc_clk
		#0;
		clk = 1'b0;
		while ( 1'b1 )
		begin
			#( PERIOD/2 );
			clk = ~clk;
		end
	end: proc_clk

	initial
	begin: proc_rst
		#0;
		rst = 1'b0;

		@( negedge clk );
		rst = 1'b1;

		#( PERIOD * 10 );
		@( negedge clk );
		rst = 1'b0;
	end: proc_rst

	initial
	begin: proc_cfg
		cfg_valid = 1'b0;

		@( posedge rst );
		@( negedge rst );

		@( negedge clk );
		cfg_valid = 1'b1;
		#( PERIOD * 5 );
		@( negedge clk );
		cfg_valid = 1'b0;
	end: proc_cfg

	initial
	begin: proc_init_ifmap
		for ( int y = 0; y < IFMAP_HEIGHT; ++y )
		begin
			for ( int x = 0; x < IFMAP_WIDTH; ++x )
			begin
				iact = 'h0;
				while ( iact === 'h0 )
				begin
					iact = $urandom_range( 4'hf );
				end
				ifmap[ y ][ x ] = iact;
				$display(
					"[ pe_array_row_tb ] ifmap[ %0d ][ %0d ] = %0d ( 0x%0h )",
					y, x, iact, iact
				);
			end
			$display();
		end
		$display();
	end: proc_init_ifmap

	initial
	begin: proc_init_filter
		for ( int y = 0; y < FILTER_HEIGHT; ++y )
		begin
			for ( int x = 0; x < FILTER_WIDTH; ++x )
			begin
				weight='h0;while(weight==='h0)begin weight=$urandom_range( 4'hf );end
				filter[ y ][ x ] = weight;
				$display(
					"[ pe_array_row_tb ] filter[ %0d ][ %0d ] = %0d ( 0x%0h )",
					y, x, weight, weight
				);
			end
			$display();
		end
		$display();
	end: proc_init_filter

	initial
	begin: proc_tx_iact
		iact = 'h0;
		iact_pkt = 'h0;
		iact_valid = 1'b0;
		iact_row_id = 'h0;
		iact_col_id = 'h0;

		@( posedge rst );
		@( negedge rst );
		#( PERIOD*10 );

		for ( int y = 0; y < OFMAP_HEIGHT + FILTER_HEIGHT; ++y )
		begin
			if ( IFMAP_OFMAP_ROW_ID_BASE + y >= IFMAP_HEIGHT )
			begin
				break;
			end

			iact_row_id = IFMAP_OFMAP_ROW_ID_BASE[ IACT_ROW_ID_WIDTH-1:0 ] + y[ IACT_ROW_ID_WIDTH-1:0 ];
			for ( int x = 0; x < IFMAP_WIDTH; )
			begin
				iact_valid = 1'b0;

				iact_col_id = x[ IACT_COL_ID_WIDTH-1:0 ];
				iact = ifmap[ iact_row_id ][ iact_col_id ];
				iact_pkt =
				{
					iact_row_id, iact_col_id, iact
				};

				@( negedge clk );
				iact_valid = 1'b1;

				if ( dut_iact_ready )
				begin
					$display(
						"@%0t [ pe_array_row_tb ] tx iact row_id=%0d, col_id=%0d, val=%0d",
						$time, iact_row_id, iact_col_id, iact
					);
					@( posedge clk );
					++x;
				end

				if ( BUBBLE )
				begin
					@( negedge clk );
					iact_valid = 1'b0;
					#IACT_DLY;
				end
			end
		end

		@( negedge clk );
		iact_valid = 1'b0;
	end: proc_tx_iact

	initial
	begin: proc_tx_weight
		weight = 'h0;
		weight_pkt = 'h0;
		weight_valid = 1'b0;
		weight_row_id = 'h0;
		weight_col_id = 'h0;

		@( posedge rst );
		@( negedge rst );
		#( PERIOD*10 );

		for ( int y = 0; y < FILTER_HEIGHT; ++y )
		begin
			weight_row_id = y[ WEIGHT_ROW_ID_WIDTH-1:0 ];
			for ( int x = 0; x < FILTER_WIDTH; )
			begin
				weight_valid = 1'b0;

				weight_col_id = x[ WEIGHT_COL_ID_WIDTH-1:0 ];
				weight = filter[ weight_row_id ][ weight_col_id ];
				weight_pkt = { weight_row_id, weight_col_id, weight };

				@( negedge clk );
				weight_valid = 1'b1;

				if ( dut_weight_ready )
				begin
					$display(
						"@%0t [ pe_array_row_tb ] tx weight row_id=%0d, col_id=%0d, val=%0d",
						$time, weight_row_id, weight_col_id, weight
					);
					@( posedge clk );
					++x;
				end

				if ( BUBBLE )
				begin
					@( negedge clk );
					weight_valid = 1'b0;
					#WEIGHT_DLY;
				end
			end
		end

		@( negedge clk );
		weight_valid = 1'b0;
	end: proc_tx_weight

	initial
	begin: proc_rx_psum
		int received_cnt;
		int expected_cnt;

		psum_rd_en = 1'b0;
		psum_rd_row_id = 'h0;
		psum_rd_col_id = 'h0;
		psum_ready = 1'b1;
		received_cnt = 0;
		// Each PE outputs a row of ofmap ( OFMAP_WIDTH elems )
		// Only OFMAP_HEIGHT / ROW_PE_CNT elements in this row of the PE array
		// operate
		expected_cnt = OFMAP_WIDTH * ROW_ACTIVE_PE_CNT;

		$display( "[ pe_array_row_tb ] Expect %0d psums", expected_cnt );

		@( posedge rst );
		@( negedge rst );
		#( PERIOD*10 );

		// Issue ready requests for each ofmap entry in row ID * ROW_PE_CNT .. (ID+1)*ROW_PE_CNT - 1
		for ( int r = 0; r < ROW_ACTIVE_PE_CNT; ++r )
		begin
			psum_rd_row_id = ( IFMAP_OFMAP_ROW_ID_BASE + r );

			for ( int c = 0; c < OFMAP_WIDTH; ++c )
			begin
				@( negedge clk );
				psum_rd_en = 1'b1;
				psum_rd_col_id = c[ PSUM_COL_ID_WIDTH-1:0 ];

				// Wait for valid psum response
				while ( !dut_psum_valid )
				begin
					@( negedge clk );
				end

				$display(
					"@%0t [ pe_array_row_tb ] PSUM [ %0d ][ %0d ] = %0d ( 0x%0h )",
					$time, dut_psum_row_id, dut_psum_col_id, dut_psum, dut_psum
				);
				@ ( posedge clk );
				++received_cnt;
			end
		end

		$display(
			"@%0t [ pe_array_row_tb ] Received %0d / %0d psums",
			$time, received_cnt, expected_cnt
		);
	end: proc_rx_psum

	initial
	begin: proc_timeout
		#TIMEOUT;
		$display( "@%0t [ pe_array_row_tb ] TIMEOUT", $time );
		$stop;
	end: proc_timeout

endmodule: pe_array_row_tb

