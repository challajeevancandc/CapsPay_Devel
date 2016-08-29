/**
 * Main's inquiry - Payroll History's EFTInfo view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.model.inquiry.EFTAccount'],
	viewModel : {
		type : 'inquiry-payrollhistory-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 700,
	height : 300,
	title : 'EFT Detail',
	layout : 'fit',
	items : [{
		xtype : 'form',
		itemId : 'eftDetailItemId',
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Name',
			itemId : 'nameItemId',
			name : 'name'

		}, {
			xtype : 'grid',
			itemId : 'eftDetailWinGridItemId',
			reference : 'eftDetailWinGrid',
			flex : 1,
			autoScroll : true,
			columns : [{
				xtype : 'rownumberer'
			}, {
				text : 'Account #',
				dataIndex : 'accountNumber',
				minWidth : 150,
				//flex : 1
			}, {
				text : 'Routing #',
				dataIndex : 'routingNumber',
				//flex : 1,
				minWidth : 150
			}, {
				text : 'Account Type',
				dataIndex : 'accountType',
				//flex : 1,
				minWidth : 100
			}, {
				text : 'EFT Account',
				dataIndex : 'eftAmount',
				//flex : 1,
				minWidth : 150
			}, {
				text : 'Check Number',
				dataIndex : 'checkNumber',
				//flex : 1,
				minWidth : 100
			}],

			store : {
				model : 'CapsPay.model.inquiry.EFTAccount'
			}

		/*
		 * , bind : { store : '{employeeEftAccountList}' }
		 */
		}

		]
	}]
});