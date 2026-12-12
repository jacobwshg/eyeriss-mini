
module pe_array
#(
	parameter int NUM_ROWS   = 4,
	parameter int ROW_PE_CNT = 4,
	parameter int LOG_ROW_PE_CNT = $clog2( ROW_PE_CNT ),

	parameter int DWIDTH = 16,

	parameter int MAX_FILTER_HEIGHT = 5,
	parameter int MAX_FILTER_WIDTH  = 5,

	parameter int MAX_OFMAP_HEIGHT = 16,
	parameter int MAX_OFMAP_WIDTH  = 16,

	parameter int MAX_IFMAP_HEIGHT = 20,
	parameter int MAX_IFMAP_WIDTH  = 20,

	parameter int WEIGHT_ROW_ID_WIDTH = $clog2( MAX_FILTER_HEIGHT ) + 1,
	parameter int WEIGHT_COL_ID_WIDTH = $clog2( MAX_FILTER_WIDTH  ) + 1,
	parameter int WEIGHT_PKT_WIDTH = WEIGHT_ROW_ID_WIDTH + WEIGHT_COL_ID_WIDTH + DWIDTH,

	parameter int IACT_ROW_ID_WIDTH = $clog2( MAX_IFMAP_HEIGHT ) + 1,
	parameter int IACT_COL_ID_WIDTH = $clog2( MAX_IFMAP_WIDTH  ) + 1,
	parameter int IACT_PKT_WIDTH = IACT_ROW_ID_WIDTH + IACT_COL_ID_WIDTH + DWIDTH,

	parameter int PSUM_ROW_ID_WIDTH = $clog2( MAX_OFMAP_HEIGHT ) + 1,
	parameter int PSUM_COL_ID_WIDTH = $clog2( MAX_OFMAP_WIDTH )  + 1,
	parameter int PSUM_PKT_WIDTH =	PSUM_ROW_ID_WIDTH + PSUM_COL_ID_WIDTH + DWIDTH,

	parameter int REG_IACT_ALLREADY = 1'b1

)(
	input  logic clk,
	input  logic rst,

	input  logic i_cfg_valid,
	input  logic [ IACT_COL_ID_WIDTH-1:0 ]   i_cfg_max_ifmap_col_id,
	input  logic [ WEIGHT_COL_ID_WIDTH-1:0 ] i_cfg_max_filter_col_id,
	input  logic [ PSUM_COL_ID_WIDTH-1:0 ]   i_cfg_max_ofmap_col_id,
	input  logic [ WEIGHT_ROW_ID_WIDTH-1:0 ] i_cfg_max_filter_row_id,	

	input  logic [ NUM_ROWS-1:0 ] i_row_iact_valid,
	input  logic [ NUM_ROWS-1:0 ] [ IACT_PKT_WIDTH-1:0 ] i_row_iact_pkt,
	output logic [ NUM_ROWS-1:0 ] o_row_iact_ready,

	input  logic [ NUM_ROWS-1:0 ] i_row_weight_valid,
	input  logic [ NUM_ROWS-1:0 ] [ WEIGHT_PKT_WIDTH-1:0 ] i_row_weight_pkt,
	output logic [ NUM_ROWS-1:0 ] o_row_weight_ready,

	// Req
	input  logic [ NUM_ROWS-1:0 ] i_row_psum_rd_en,
	input  logic [ NUM_ROWS-1:0 ] [ PSUM_ROW_ID_WIDTH-1:0 ] i_row_psum_row_id,
	input  logic [ NUM_ROWS-1:0 ] [ PSUM_COL_ID_WIDTH-1:0 ] i_row_psum_col_id,
	// Resp
	input  logic [ NUM_ROWS-1:0 ] i_row_psum_ready,
	output logic [ NUM_ROWS-1:0 ] o_row_psum_valid,
	output logic [ NUM_ROWS-1:0 ] [ PSUM_PKT_WIDTH-1:0] o_row_psum_pkt

);

	localparam int WEIGHT_SPAD_SIZE = ( 1 << WEIGHT_COL_ID_WIDTH );
	localparam int IACT_SPAD_SIZE   = ( 1 << IACT_COL_ID_WIDTH );
	localparam int PSUM_SPAD_SIZE   = ( 1 << PSUM_COL_ID_WIDTH );

	generate
	for ( genvar gi = 0; gi < NUM_ROWS; ++gi )
	begin: genblk_row

		pe_array_row #(
			.ID					( gi ),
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

		) u_pe_array_row (
			.clk					( clk ),
			.rst					( rst ),

			.i_cfg_valid			( i_cfg_valid ),
			.i_cfg_max_ifmap_col_id	( i_cfg_max_ifmap_col_id ),
			.i_cfg_max_filter_col_id( i_cfg_max_filter_col_id ),
			.i_cfg_max_ofmap_col_id	( i_cfg_max_ofmap_col_id ),
			.i_cfg_max_filter_row_id( i_cfg_max_filter_row_id ),

			.i_iact_valid			( i_row_iact_valid[ gi ] ),
			.i_iact_pkt				( i_row_iact_pkt  [ gi ] ),
			.o_iact_ready			( o_row_iact_ready[ gi ] ),

			.i_weight_valid			( i_row_weight_valid[ gi ] ),
			.i_weight_pkt			( i_row_weight_pkt  [ gi ] ),
			.o_weight_ready			( o_row_weight_ready[ gi ] ),
	
			.i_psum_rd_en			( i_row_psum_rd_en    [ gi ] ),
			.i_psum_row_id			( i_row_psum_row_id[ gi ] ),
			.i_psum_col_id			( i_row_psum_col_id[ gi ] ),

			.i_psum_ready			( i_row_psum_ready[ gi ] ),
			.o_psum_valid			( o_row_psum_valid[ gi ] ),
			.o_psum_pkt				( o_row_psum_pkt  [ gi ] )
		);

	end:   genblk_row
	endgenerate

endmodule: pe_array

