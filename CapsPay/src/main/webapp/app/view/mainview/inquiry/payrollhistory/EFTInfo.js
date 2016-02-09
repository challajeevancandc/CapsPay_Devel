/**
 * Main's inquiry - Payroll History's EFTInfo view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo', {
	extend : 'Ext.window.Window',
	viewModel : {
		type : 'inquiry-payrollhistory-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 650,
	height : 300,
	title : 'EFT Detail',
	layout:'fit',
	items:[{
		xtype:'form',
		itemId : 'eftDetailItemId',
		bodyPadding : 5,
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype:'displayfield',
			fieldLabel:'Name',
			name:'name'
			
		}, {
			xtype : 'grid',
			reference : 'eftDetailWinGrid',
			flex : 1,
			autoScroll : true,
			columns : [ {
				xtype:'rownumberer'
			},{
				text : 'Account #',
				dataIndex : 'accountNumber',
				minWidth : 150,
				flex : 1
			}, {
				text : 'Routing #',
				dataIndex : 'routingNumber',
				flex : 1,
				minWidth : 150
			}, {
				text : 'Account Type',
				dataIndex : 'accountType',
				flex : 1,
				minWidth : 150
			},
			 {
				text : 'EFT Account',
				dataIndex : 'eftAccount',
				flex : 1,
				minWidth : 150
			}
			],
			bind : {
				store : '{employeeEftAccountList}'
			}
		}

		]
	}]
});