/**
 * TC's setup - Lookup Employee view
 * 
 * @author svangara
 * 
 */

Ext.define('CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindowController', 'CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindowModel'],
	controller : 'batch-lookupemployee-viewctrl',
	viewModel : {
		type : 'batch-lookupemployee-viewmodel'
	},
	// parentViewController : null,
	xtype : 'lookupEmployeeWindow',
	gridReference : 'lookupEmployeeSearchGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Employee Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			labelSeparator : '',
			labelAlign : 'top',
			margin : '0 0 0 0'
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Last Name',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '35%',
			maxWidth : 200,
			reference : 'txtLastName',
			name : 'lastName',
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'First Name',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '35%',
			maxWidth : 200,
			reference : 'txtFirstName',
			name : 'firstName',
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'SSN',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 100,
			reference : 'txtSSN',
			name : 'ssn',
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'button',
			text : 'Search',
			margin : '25 10 0 10',
			listeners : {
				click : 'onSearchLookupBtnClick'
			}
		}]
	}, {
		xtype : 'grid',
		reference : 'lookupEmployeeSearchGrid',
		modelName : 'CapsPay.model.project.ProjectEmployee',
		flex : 1,
		autoScroll : true,
		title : 'Employee Search',
		columns : [{
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			minWidth : 150,
			hidden : true
		}, {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Contract Name',
			dataIndex : 'contractName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Union Id',
			dataIndex : 'unionId',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Occ',
			dataIndex : 'occupationCode',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Schedule Code',
			dataIndex : 'scheduleCode',
			flex : 1,
			minWidth : 150
		}, {
			text : 'clientEmployeeId',
			dataIndex : 'clientEmployeeId',
			hidden : true,
			minWidth : 150
		}, {
			text : 'projectEmployeeId',
			dataIndex : 'projectEmployeeId',
			hidden : true,
			minWidth : 150
		}, {
			text : 'contractUnionId',
			dataIndex : 'contractUnionId',
			hidden : true,
			minWidth : 150
		}, {
			text : 'contractUnionScheduleId',
			dataIndex : 'contractUnionScheduleId',
			hidden : true,
			minWidth : 150
		}, {
			text : 'occupationId',
			dataIndex : 'occupationId',
			hidden : true,
			minWidth : 150
		}, {
			text : 'Pay Rate',
			dataIndex : 'payrate',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Rate Units',
			dataIndex : 'rateUnits',
			flex : 1,
			minWidth : 100
		}],
		bind : {
			store : '{lookupEmployeeList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}

	]
});