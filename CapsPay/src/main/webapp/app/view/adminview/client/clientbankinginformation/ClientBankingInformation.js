/**
 * Client - Client Banking Information view .
 * 
 * @author svangara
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
		region : 'north',
		xtype : 'form',
		reference : 'clientACHForm',
		layout : 'column',
		fieldDefaults : {
			labelSeparator : ''
		},
		bodyPadding : '5 0 0 5',
		items : [{
			columnWidth : 0.60,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			xtype : 'container',
			layout : 'column',
			items : [{
				columnWidth : 0.60,
				maxWidth : 300,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'checkbox',
					selectOnFocus : true,
					fieldLabel : 'Consolidate ACH Debit to One Transaction',
					width : '100%',
					labelWidth : 250,
					reference : 'consolidateACHDebit',
					name : 'isACHDebitConsolidateToOneTransaction'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'ACH Debit Processing - Special Requirements',
					width : '100%',
					labelWidth : 250,
					reference : 'achDebitProcessing',
					name : 'isACHDebitSpecialRequirements'
				}]
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'customtextarea',
					fieldLabel : 'ACH Debit Notes',
					width : '100%',
					reference : 'txtACHDebitNotes',
					name : 'achDebitNotes',
					fieldStyle : {
						'min-height' : '45px'
					}
				}]
			}, {
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'button',
					text : 'Save',
					reference : 'achSavebtn',
					handler : 'onACHSaveBtnClick'
				}]
			}]
		}]
	}, {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.ClientBankingInformation',
		reference : 'clientBankingInformationGrid',
		tbar : [],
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
		}, {
			text : 'Restrict Bank to this Project',
			dataIndex : 'projectName',
			minWidth : 300,
			flex : 1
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