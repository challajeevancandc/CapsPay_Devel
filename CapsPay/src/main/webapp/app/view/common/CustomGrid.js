/**
 * This view/class is used provide search functionality in grid
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.common.CustomGrid', {
	extend : 'Ext.grid.Panel',
	xtype : 'customgrid',
	requires : ['Ext.grid.Panel', 'Ext.grid.plugin.CellEditing', 'Ext.grid.plugin.RowEditing', 'Ext.grid.filters.Filters', 'Ext.PagingToolbar'],
	rowLines : true,
	columnLines : true,
	/* Configurable properties */
	enableGridSearch : false,
	gridMode : 'local',
	minChars : 2,
	searchTbPos : 'top',
	bodyBorder : true,
	searchTextDisplay : 'Search...', // to display empty text in search field
	enableGridFilter : false, // config parameter to enable the grid level
	isAllowGridClearFilter : true,
	// filtering -> true- enable false-disable
	titleText : '',
	titleBatchStatus: '',
	batchErrorText: '',
	enableCellEditing : false,
	enableDDCellEditing : false,
	enableRowEditing : false,
	enableGridNewBtn : false,
	enableGridDuplicateBtn : false,
	enableGridCopyBtn : false,
	enableGridSaveBtn : false,
	enableGridDeleteBtn : false,
	enableGridRefreshBtn : false,
	btnNew : null,
	btnSave : null,
	btnDelete : null,
	btnRefresh : null,
	btnCopy : null,
	btnDuplicate : null,
	btnClearFilter : null,
	enablePGCellEditing : false,
	/* end */
	// config property to enable the pagination
	enablePaging : {
		storeName : '',
		buttons : null,
		refresh : true
	},
	viewConfig : {
		loadMask : true,
		emptyText : 'No records available',
		deferEmptyText : false
	},
	listeners : {
		beforeitemclick : 'onBeforeGridRecordSelect',
		itemclick : 'onGridRecordSelect',
		itemkeyup : 'onGridRecordSelectKeyboard'
	},

	initComponent : function() {
		var me = this; // here me denotes the grid object
		me.plugins = [];
		// Apply remote search in grid
		if (me.enableGridSearch) {
			me.features = [{
				ftype : 'searching',
				minChars : me.minChars,
				mode : me.gridMode,
				position : me.searchTbPos,
				searchTextDisplay : me.searchTextDisplay
			}];
		}
		// End

		// add paging toolbar bottom
		if (me.enablePaging.storeName != '') {
			var pagingToolbar = null;
			// code to add extra button in paging toolbar except default
			if (me.enablePaging.buttons != null) {
				pagingToolbar = Ext.create('Ext.PagingToolbar', {
					bind : {
						store : me.enablePaging.storeName
					},
					// enableOverflow : true,
					prependButtons : true,
					cls : 'pagingCls',
					layout : {
						pack : 'center'
					},
					items : me.enablePaging.buttons,
					displayInfo : true,
					displayMsg : 'Displaying records {0} - {1} of {2}',
					emptyMsg : "No records to display"
				});
				if (me.enablePaging.refresh == false) {
					pagingToolbar.down('#refresh').hide()
				}
			} else {

				pagingToolbar = Ext.create('Ext.PagingToolbar', {
					bind : {
						store : me.enablePaging.storeName
					},
					// enableOverflow : true,
					prependButtons : false,
					cls : 'pagingCls',
					layout : {
						pack : 'center'
					},
					displayInfo : true,
					displayMsg : 'Displaying records {0} - {1} of {2}',
					emptyMsg : "No records to display"
				});
			}
			me.bbar = pagingToolbar;
		}

		/*
		 * // Apply grid column level filtering if (me.enableGridFilter) { // Add column level filter plugin in grid columns me.plugins.push(Ext.create('Ext.grid.filters.Filters')); if (me.columns.length >= 0) { for (var i = 0; i < me.columns.length; i++) { if (me.columns[i].xtype != 'rownumberer' ||
		 * me.columns[i].xtype == undefined) { if (me.columns[i].filter == undefined || me.columns[i].filter == null) me.columns[i].filter = { //type : 'string', itemDefaults : { emptyText : 'Search for...' } }; } } } } // End filetering
		 */
		// Adding Toolbar items of grid based upon conditions
		var gridToolBarItems = [];

		if (me.titleText != '') {
			gridToolBarItems.push({
				xtype : 'tbtext',
				cls : 'lblCls',
				column:0,
				row:0,
				reference : 'titleInfo',
				hidden : me.titleText != '' ? false : true,
				text : me.titleText
			});
		}
		if (me.titleBatchStatus != '') {
			gridToolBarItems.push({
				xtype : 'tbtext',
				cls : 'lblCls',
				column:0,
				row:1,				
				reference : 'batchStatusInfo',
				hidden : me.titleBatchStatus != '' ? false : true,
				text : me.titleBatchStatus
			});
		}
		if (me.batchErrorText != '') {
			gridToolBarItems.push({
				xtype : 'tbtext',
				reference : 'batchErrorInfo',
				hidden : me.batchErrorText != '' ? false : true,
				text : me.batchErrorText
			});
		}
		if (me.enableGridNewBtn) {
			me.btnNew = Ext.create('Ext.button.Button', {
				text : 'New',
				handler : function(btn) {
					me.addNew(btn, me);
				}
			});
			// gridToolBarItems.push('-');
			gridToolBarItems.push(me.btnNew);
		}
		if (me.enableGridSaveBtn) {
			me.btnSave = Ext.create('Ext.button.Button', {
				text : 'Save',
				handler : function(btn) {
					me.saveRecords(btn, me);
				}
			});
			// gridToolBarItems.push('-');
			gridToolBarItems.push(me.btnSave);
		}
		if (me.enableGridDeleteBtn) {
			me.btnDelete = Ext.create('Ext.button.Button', {
				text : 'Delete',
				handler : function(btn) {
					me.deleteCurrentRecord(btn, me);
				}
			});
			// gridToolBarItems.push('-');
			gridToolBarItems.push(me.btnDelete);
		}
		if (me.enableGridDuplicateBtn) {
			me.btnDuplicate = Ext.create('Ext.button.Button', {
				text : 'Duplicate',
				handler : function(btn) {
					me.createDuplicateRecord(btn, me);
				}
			});
			// gridToolBarItems.push('-');
			gridToolBarItems.push(me.btnDuplicate);
		}
		if (me.enableGridCopyBtn) {
			me.btnCopy = Ext.create('Ext.button.Button', {
				text : 'Copy',
				handler : function(btn) {
					me.createCopyOfExistingRecord(btn, me);
				}
			});
			// gridToolBarItems.push('-');
			gridToolBarItems.push(me.btnCopy);
		}

		if (me.enableGridRefreshBtn) {
			me.btnRefresh = Ext.create('Ext.button.Button', {
				text : 'Refresh List',
				iconCls: 'x-fa fa-refresh color-green small-btn-font-size',
				handler : function(btn) {
					me.refreshGridList(btn, me);
				}
			});
			// gridToolBarItems.push('-');
			gridToolBarItems.push(me.btnRefresh);
		}

		/*
		 * // Add clear filter button if (me.enableGridFilter && me.isAllowGridClearFilter) { me.btnClearFilter = { xtype : 'button', text : 'Clear Filter', iconCls : 'clearFilter-icon', iconAlign : 'left', scale : 'small', handler : function (btn){ //remove filters on clear filter btn Click
		 * Helper.removeFilters(me); } };
		 * 
		 * //gridToolBarItems.push('-'); gridToolBarItems.push(me.btnClearFilter); }
		 */
		// end of clear filter button
		if (gridToolBarItems.length != 0) {

			if (me.tbar != null)
				me.tbar = me.tbar.concat(gridToolBarItems); // if already tbar items present in grid then add other items at the end of existing items
			else
				me.tbar = gridToolBarItems;
		}

		// Add cell editing plugin
		if (me.enableCellEditing) {
			me.plugins.push(Ext.create('Ext.grid.plugin.CellEditing', {
				clicksToEdit : 1,
				// errorSummary: false,
				// revertInvalid: true,
				pluginId : 'cellplugin'
			}));

		}
		// Add cell editing plugin
		if (me.enableDDCellEditing) {
			me.plugins.push(Ext.create('Ext.grid.plugin.CellEditing', {
				clicksToEdit : 1,
				// errorSummary: false,
				// revertInvalid: true,
				pluginId : 'cellplugin',
				listeners : {
					'beforeedit' : function(editor, context) {
						var selectedList = editor.grid.getSelection();
						var currentRecord = context.record;
						var returnType = false;
						for(var i = 0; i < selectedList.length; i++) {
							var selRecord = selectedList[i];
							if(selRecord.get('checkNumber') == currentRecord.get('checkNumber')) {
								returnType = true;
								break;
							}
						}
						return returnType;
					},
					afteredit: function(editor, ctx, rec, index) {
						ctx.record.set('effectiveDate', Ext.util.Format.date(ctx.record.get('effectiveDate'), 'Y-m-d'));
					}
				}
			}));

		}
		// Add row editing plugin
		if (me.enableRowEditing) {
			me.plugins.push(Ext.create('Ext.grid.plugin.RowEditing', {
				clicksToEdit : 1,
				// errorSummary: false,
				// revertInvalid: true,
				pluginId : 'rowPlugin'
			}));

		}
		if (me.enableGridFilter) {
			// Add column level filter plugin in grid columns

			var multisearch = {
				ptype : 'saki-gms',
				iconColumn : false,
				clearItemIconCls : 'icon-settings',
				pluginId : 'gms',
				height : 30,
				filterOnEnter : false
			};
			me.plugins.push(multisearch);
		}
		// Edit Paid Gross Logic for TimeCard screen
		if (me.enablePGCellEditing) {
			me.plugins.push(Ext.create('Ext.grid.plugin.CellEditing', {
				clicksToEdit : 1,
				pluginId : 'cellplugin',
				listeners : {
					beforeedit : function(editor, context) {
						var timecardview = Ext.ComponentQuery.query('#timecardGridItemId')[0];
						var itemsView = Ext.ComponentQuery.query('batch-timecard')[0];
						var selectedList = timecardview.getSelectionModel().getSelection()[0].data;
						var index = timecardview.getStore().find('timecardHeaderId', selectedList.timecardHeaderId);
						var status = timecardview.getStore().getData().getAt(index).get('timecardStatus');
						if (selectedList.isBatchDefault != 1 || selectedList.timecardType != 'HRC' || selectedList.batchStatus != 'Open') {
							return false;
						}
						if (status == 'PROCESSED' || status == 'ERRORED' || status == '') {
							return true;
						} else {
							return false;
						}
					},
					afteredit: function(editor, ctx, rec, index) {
						var timecardview = Ext.ComponentQuery.query('#timecardGridItemId')[0];
						var itemsView = Ext.ComponentQuery.query('batch-timecard')[0];
						var selectedList = timecardview.getSelectionModel().getSelection()[0].data;
						itemsView.getController().onSavePaidGrossBtnClick();
						// get the index value
						var index = timecardview.getStore().find('timecardHeaderId', selectedList.timecardHeaderId);
						timecardview.getStore().getData().getAt(index).set('paidGross' ,ctx.value);
						timecardview.getStore().getData().getAt(index).set('timecardStatus' ,'QUEUE');
						timecardview.getStore().getData().getAt(index).set('isErrored', 5)
					}
				}
			}));
		}
		me.callParent();

		// Apply grid column level filtering
		/*
		 * if (me.enableGridFilter) { // Add column level filter plugin in grid columns me.plugins.push(Ext.create('Ext.grid.filters.Filters')); if (me.columns.length >= 0) { for (var i = 0; i < me.columns.length; i++) { if (me.columns[i].xtype != 'rownumberer' || me.columns[i].xtype == undefined) {
		 * if (me.columns[i].filter == undefined || me.columns[i].filter == null) me.columns[i].filter = { type : me.getFieldType(me,me.columns[i]), //'string', itemDefaults : { emptyText : 'Search for...' } }; } } } }
		 */

		// End filetering
		// me.plugins=plugins;
		// End filetering
	},

	getFieldType : function(me, column) {
		var model, field, type;
		// modified the model creation
		if (me.modelName != undefined) {
			model = Ext.create(me.modelName, {
				requires : [me.modelName]
			});
		} else {
			model = me.store.getModel();
		}
		// end of creating Model
		// If no filter type given, first try to get it from the data field.
		field = model && model.getField(column.dataIndex);
		type = field && field.type;
		if (type == 'int' || type == 'float') {
			type = 'number';
		}
		if (type == undefined || type == null || type == 'auto') {
			type = 'string';
		}
		return type;
	},
	addNew : function(btn, currentGrid) {

		// get model of grid store
		var model = currentGrid.getStore().getModel().create();
		var fields = model.getFields();
		var emptyRecord = {};
		for (var i = 0; i < model.getFields().length; i++ ) {
			var fieldName = fields[i].name;
			emptyRecord[fieldName] = "";
		}

		currentGrid.getStore().insert(0, emptyRecord);
		currentGrid.getPlugin('cellplugin').startEditByPosition({
			row : 0,
			column : 0
		});
	},
	deleteCurrentRecord : function(btn, currentGrid) {
	},
	saveRecords : function(btn, currentGrid) {
	},
	createDuplicateRecord : function(btn, currentGrid) {
	},
	createCopyOfExistingRecord : function(btn, currentGrid) {
	},
	refreshGridList : function(btn, currentGrid) {
		currentGrid.getStore().load();
		if (currentGrid.btnDuplicate)
			currentGrid.btnDuplicate.setDisabled(true);
		if (currentGrid.btnDelete)
			currentGrid.btnDelete.setDisabled(true);
		if (currentGrid.btnCopy)
			currentGrid.btnCopy.setDisabled(true);
	}
});