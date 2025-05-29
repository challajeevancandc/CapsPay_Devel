/**
 * Eor employee Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch', {
	extend : 'Ext.window.Window',
	requires : ['Ext.toolbar.Paging', 'Ext.grid.Panel', 'Ext.window.Window', 'CapsPay.view.common.eoremployeesearch.EorEmployeeSearchController', 'CapsPay.view.common.eoremployeesearch.EorEmployeeSearchModel'],
	controller : 'eoremployeesearch-viewctrl',
	viewModel : {
		type : 'eoremployeesearch-viewmodel'
	},
	xtype : 'eorEmployeeSearchWindow',
	gridReference : 'eorEmployeeSearchGrid',
	modal : true,
	autoShow : true,
	width : 820,
	height : 500,
	layout : 'fit',

	title : 'Eor Employee Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'panel',
		bodyPadding : '5 5 5 5',
		height : 35,
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'searchType',
			displayField : 'searchBy',
			reference : 'empSearchCombo',
			// value : 'SSN',
			queryMode : 'local',
			forceSelection : true,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{eorEmployeeSearchComboList}'
			},
			name : '',
			listeners : {
				change : 'onEmpSearchComboSelect'
			}
		}, {
			// width : 100,
			xtype : 'textfield',
			margin : '0 0 0 10',
			reference : 'txtSSN',
			width : '100%',
			maxWidth : 100,
			name : 'ssn',
			maskType : 'ssn',
			maskRe : /[+0-9]/,
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			reference : 'txtEmployee',
			hidden : true,
			width : '100%',
			maxWidth : 100,
			name : '',
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			reference : 'txtEmployee1',
			hidden : true,
			width : '100%',
			maxWidth : 100,
			name : '',
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}, {
			xtype : 'hiddenfield',
			margin : '0 0 0 10',
			reference : 'targetSSN',
			hidden : true,
			width : '100%',
			maxWidth : 100,
			name : ''
		}, {
			xtype : 'button',
			text : 'Submit',
			margin : '0 0 0 10',
			listeners : {
				click : 'onSubmitBtnClick'
			}
		}]
	}, {
		xtype : 'grid',
		modelName : 'CapsPay.model.eor.EorEmployee',
		reference : 'eorEmployeeSearchGrid',
		flex : 1,
		autoScroll : true,
		title : 'Search Results',
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Client Number',
			dataIndex : 'clientNumber',
			width : 120,
			flex : 1
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			width : 120,
			flex : 1
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			width : 110
		}, {
			text: 'SSN',
			dataIndex: 'ssn',
			flex: 1,
			width: 90
		}, {
			text : 'Alternate ID',
			dataIndex : 'clientEmployeeAlternateID',
			flex : 1,
			width : 90,
			renderer: function(value, metaData, record) {
				if (value == null || value == 0) {
					return '';
				}
				return value;
			}
		}, {
			text : 'ETCEmployeeID',
			dataIndex : 'alternateEmployeeID',
			flex : 1,
			width : 90
		}, {
			text : 'Employee Type',
			dataIndex : 'employeeType',
			flex : 1,
			width : 130
		}, {
			text : 'State',
			dataIndex : 'state',
			// flex : 1,
			width : 60
		}, {
			text : 'Phone',
			dataIndex : 'phone',
			flex : 1,
			width : 90
		}, {
			text : 'Corporation',
			dataIndex : 'corporationName',
			flex : 1,
			width : 160
		}],
		bind : {
			store : '{eorEmpolyeeSearchList}'
		},
		listeners: {
			headerclick : function(header, column, value,reecord, cell, rowIndex, e, eOpts,grid, headerCt, eOpts) {
				if( column.dataIndex == 'clientEmployeeAlternateID') {
					var store = header.up('grid').getStore();
					store.each(function(record) {
						if (record.get('clientEmployeeAlternateID') == 0 || record.get('clientEmployeeAlternateID') == null) {
							record.set('clientEmployeeAlternateID', '');


						}
					});
					store.getView().refresh();
				}

			}
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		},
		dockedItems : [{
			xtype : 'pagingtoolbar',
			bind : {
				store : '{eorEmpolyeeSearchList}' // same store GridPanel is using
			},
			dock : 'bottom',
			displayInfo : true
		}]
	}]
});