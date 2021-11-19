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
	width : 950,
	height : 550,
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
			columnWidth : .60,
			xtype : 'combo',
			selectOnFocus : true,
			hidden : true,
			margin : '0 0 0 10',
			//fieldLabel : 'Customer Num',
			labelWidth : 110,
			valueField : 'clientId',
			displayField : 'amCustomerNum',
			itemId : 'customerNumCombo',
			reference : 'customerNumCombo',
			emptyText : 'Enter minimum 4 Chars',
			hideTrigger : true,
			name : '',
			listConfig : {
				minWidth :50
			},
			queryMode : 'local',
			bind : {
				store : '{eorEmployeeCustomerNum}'
			},
			listeners : {
				specialkey : 'onCustomerNumSearch' 
			}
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
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			width : 80
		}, {
			text : 'ETC Employee ID',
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
			width : 80
		}, {
			text : 'Corporation',
			dataIndex : 'corporationName',
			flex : 1,
			width : 160
		}],
		bind : {
			store : '{eorEmpolyeeSearchList}'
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