/**
 * Lookup Employee window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindowController', 'CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindowModel'],
	controller : 'project-projectemployee-lookupemployeesearch-viewctrl',
	viewModel : {
		type : 'project-projectemployee-lookupemployeesearch-viewmodel'
	},
	// parentViewController : null,
	xtype : 'lookupEmployeeSearchWindow',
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
			maskType : 'ssn',
			maskRe : /[+0-9]/,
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
		modelName : 'CapsPay.model.client.EorClientEmployee',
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
			dataIndex : 'sscn',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Employee Type',
			dataIndex : 'employeeType',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Client Employee Id',
			dataIndex : 'clientEmployeeId',
			flex : 1,
			minWidth : 150
		}],
		bind : {
			store : '{lookupEmployeeSearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}]
});