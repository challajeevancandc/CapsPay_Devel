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
	titleText : '',
	// filtering -> true- enable false-disable
	/* end */
	viewConfig : {
		loadMask : false
	},
	initComponent : function() {
		var me = this; // here me denotes the grid object
		// Apply remote search in grid
		if (me.gridSearchEnabled) {
			me.features = [ {
				ftype : 'searching',
				minChars : me.minChars,
				mode : me.gridMode,
				position : me.searchTbPos,
				searchTextDisplay : me.searchTextDisplay
			} ];
		}
		// End

		// Apply grid column level filtering
		if (me.gridFilterEnabled) {
			// Add column level filter plugin in grid columns
			me.plugins='gridfilters';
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

		// Add clear filter button
		if (me.gridFilterEnabled) {
			me.tbar = [
					{
						xtype : 'tbtext',
						cls : 'titleTextCls',
						text : me.titleText
					},
					{
						xtype : 'tbseparator'
					},
					{
						xtype : 'button',
						text : 'Clear Filter',
						iconCls : 'clearFilter-icon',
						iconAlign : 'left',
						scale : 'small',
						handler : function(btn) {
							var len = me.getColumns().length;
							var columns = me.getColumns();
							// To remove the text from filter
							for (var i = 0; i < len; i++) {
								var filter = columns[i].filter;
								if (columns[i].xtype != 'rownumberer'
										&& filter.inputItem != undefined) {

									if (filter.type == 'int'
											|| filter.type == 'float') {
										filter.filter.setValue({
											eq : null,
											lt : null,
											gt : null
										});
									} else if (filter.type == 'date') {
										filter.filter.setValue({
											on : null,
											after : null,
											before : null
										});
									} else if (filter.type == 'boolean'
											&& filter.dataIndex == 'IsActive'
											&& filter.defaultValue) {
										filter.filter.setValue(true);

									} else {
										filter.filter.setValue("");
									}

								}
							}
							// To remove the all filters
							me.clearFilters(true);
						}
					} ];
		}

		me.callParent();

	}
});