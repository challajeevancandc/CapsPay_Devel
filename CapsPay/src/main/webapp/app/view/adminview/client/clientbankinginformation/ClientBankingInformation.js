/**
 * Client - Client Banking Information view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformation', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientbankinginformation',
	title : 'Client Banking Information',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformationModel', 'CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformationController',
			'CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformationForm'],
	controller : 'client-clientbankinginformation-viewctrl',
	viewModel : {
		type : 'client-clientbankinginformation-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'clientBankingInformationGrid',
	formReference : 'clientBankingInformationForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.ClientBankingInformation',
		reference : 'clientBankingInformationGrid',
		tbar : [{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Consolidate ACH Debit to One Transaction',
				labelSeparator : '',
				reference : 'consolidateACHDebit',
				labelWidth : 230,
				name : 'isACHDebitConsolidateToOneTransaction'				
			}, {
				xtype : 'checkbox',
				fieldLabel : 'ACH Debit Processing - Special Requirements',
				labelSeparator : '',
				reference : 'achDebitProcessing',
				margin : '0 0 0 30',
				labelWidth : 250,
				name : 'isACHDebitSpecialRequirements'
			}, {
				xtype : 'button',
				text : 'ACH Update',
				margin : '0 0 0 30',
				reference : 'achUpdatebtn',
				listeners : {
					click : 'onACHUpdateBtnClick'
				}
			}]
		}],
		columns : [{
			xtype : 'rownumberer'
		}, {
			text : 'clientBankingInformationId',
			minWidth : 120,
			hidden : true,
			dataIndex : 'clientBankingInformationId'
		}, {
			text : 'Order of Payment',
			dataIndex : 'sequence',
			minWidth : 130
		}, {
			text : 'Active',
			dataIndex : 'isActive',
			minWidth : 130,
			align : 'center',
			renderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
				var checked = parseInt(value);
				return '<img src="resources/images/' + (checked ? "checked.gif" : "unchecked.gif") + '">';
			}
		}, {
			text : 'Bank Name',
			dataIndex : 'bankName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Account Type',
			dataIndex : 'accountType',
			minWidth : 120
		}, {
			text : 'Bank Account',
			dataIndex : 'bankAccount',
			minWidth : 130
		}, {
			text : 'Bank Route',
			dataIndex : 'bankRoute',
			minWidth : 120
		}, {
			text : 'Limit Amount',
			dataIndex : 'limitAmount',
			minWidth : 120,
			renderer : Ext.util.Format.numberRenderer('0.00')
		}],
		region : 'center',
		bind : {
			store : '{clientBankingInformationList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'client-clientbankinginformationform',
		url : 'clientBankingInformationController/saveOrUpdateClientBankingInformation',
		region : 'south',
		flex : 2,
		maxHeight : 370,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClientBankingInformation',
		reference : 'clientBankingInformationForm'
	}]
});