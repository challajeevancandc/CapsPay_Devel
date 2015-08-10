/**
 * Main's client - ClientEmployees view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployees.ClientEmployees', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientemployees',
	title : 'Project Accrued',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.client.clientemployees.ClientEmployeesModel',
			'CapsPay.view.mainview.client.clientemployees.ClientEmployeesController',
			'CapsPay.view.mainview.client.clientemployees.ClientEmployeesForm' ],
	controller : 'client-clientemployees-viewctrl',
	viewModel : {
		type : 'client-clientemployees-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'clientEmployeesGrid',
	formReference : 'clientEmployeesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		region : 'center',
		reference : 'clientEmployeesGrid',
		enablePaging : {
			storeName : '{clientEmployeesList}',
			buttons : [ {
				xtype : 'button',
				text : 'EOR-Emp',
				iconCls : '',
				handler : 'onEOREmpBtnClick'
			}, {
				xtype : 'tbseparator'
			} ]
		},

		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'idClient',
			dataIndex : 'idclient',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Idemployee',
			dataIndex : 'idemployee',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			minWidth : 250
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			minWidth : 250
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			minWidth : 150
		}, {
			text : 'Email',
			dataIndex : 'email',
			minWidth : 200
		}, {
			text : 'Corp Ind',
			dataIndex : 'isCorpInd',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Suta State',
			dataIndex : 'sutaState',
			minWidth : 150
		}, {
			text : 'W-comp Type',
			dataIndex : 'wcompTypeCode',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Am Employee Num',
			dataIndex : 'amEmployeeNum',
			minWidth : 100,
			hidden : true
		}],
		bind : {
			store : '{clientEmployeesList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'client-clientemployeesform',
		url : '',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'clientEmployeesForm'
	} ]
});