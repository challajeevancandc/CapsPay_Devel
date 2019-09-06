
Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckSearch', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.model.inquiry.EmployeeCheck', 'CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckSearchController'],
	controller : 'inquiry-employeechecksearch-viewctrl',
	viewModel : {
		type : 'inquiry-employeecheck-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 700,
	height : 300,
	title : 'Employee Detail',
	layout : 'fit',
	items : [{
		xtype : 'form',
		itemId : 'employeeCheckItemId',
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [{
			xtype : 'grid',
			itemId : 'employeeCheckDetailWinGridItemId',
			reference : 'employeeCheckDetailWinGrid',
			flex : 1,
			autoScroll : true,
			columns : [{
				xtype : 'rownumberer'
			}, {
				text : 'SSN #',
				dataIndex : 'payeeSSN',
				minWidth : 150
			}, {
				text : 'Payee Name',
				dataIndex : 'payeeName',
				minWidth : 150
			}, {
				text : 'Client Name',
				dataIndex : 'clientName',
				minWidth : 150
			}],
			store : {
				model : 'CapsPay.model.inquiry.EmployeeCheck'
			}, 
			listeners : {
				itemdblclick : 'onEmployeeCheckRecordSelect'
			},
		}]
	}]
});