/**
 * This view/class is used provide search functionality in grid
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.common.SearchGrid', {
	extend : 'Ext.grid.Panel',
	xtype : 'searchgrid',
	requires : [ 'Ext.grid.Panel', 'CapsPay.util.Searching' ],
	/* Configurable properties */
	gridSearchEnabled : true,
	gridMode : 'local',
	minChars : 2,
	searchTbPos : 'top',
	searchTextDisplay : 'Search...', // to display empty text in search field
	gridFilterEnabled : true, // config parameter to enable the grid level
	// filtering -> true- enable false-disable
	/* end */
	viewConfig:{
		loadMask:false
	},
	initComponent : function() {
		// debugger;
		var me = this;
		if (me.gridSearchEnabled) {
			me.features = [ {
				ftype : 'searching',
				minChars : me.minChars,
				mode : me.gridMode,
				position : me.searchTbPos,
				searchTextDisplay : me.searchTextDisplay
			} ];
		}

		// Apply grid column level filtering
		if (me.gridFilterEnabled) {
			if (me.columns.length >= 0) {
				for (var i = 0; i < me.columns.length; i++) {
					if (me.columns[i].xtype != 'rownumberer'
							|| me.columns[i].xtype == undefined) {
						if (me.columns[i].filter == undefined
								|| me.columns[i].filter == null)
							me.columns[i].filter = {
								type : 'string',
								itemDefaults : {
									emptyText : 'Search for...'
								}
							};
					}
				}
			}
		}
		// End filetering

		me.callParent();

	}
});