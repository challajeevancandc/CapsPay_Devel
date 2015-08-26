/**
 * Main's eor - Eor Employee -> TrustFund view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeTrustFund', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-trustfund',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeetrustfundGrid',
	formReference : 'eoremployeetrustfundForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeTrustFundForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'grid',
//			margin : '5 0 0 0',
			// width : '85%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'State',
				dataIndex : 'state',
				// flex : 1,
				minWidth : 90
			}, {
				text : 'Active',
				dataIndex : 'active',
//				flex : 1,
				minWidth : 60
			}, {
				text : 'Effective Date',
				dataIndex : 'effectiveDate',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Expiry Date',
				dataIndex : 'expiryDate',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Account Number',
				dataIndex : 'accountNumber',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Vendor No',
				dataIndex : 'vendorNo',
				// flex : 1,
				minWidth : 100
			}, {
				text : 'Vendor Name',
				dataIndex : 'vendorName',
				 flex : 1,
				minWidth : 100
			}, {
				text : 'Vendor No2',
				dataIndex : 'vendor2number',
				// flex : 1,
				minWidth : 100
			}, {
				text : 'Vendor2 Name',
				dataIndex : 'vendor2Name',
				 flex : 1,
				minWidth : 100
			}, {
				text : 'Outstanding Credit',
				dataIndex : 'outstandingCredit',
				// flex : 1,
				minWidth : 100
			} ],
			bind : {
				store : '{trustFundList}'
			},
			flex : 1,
			split : true
		}, 
		{
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack:'center'
			},
			items : [ {
				xtype : 'button',
				text : 'Add / Update',
				handler : 'onAddUpdateBtnClick'//onSaveBtnClick
			}, {
				xtype : 'button',
				text : 'Clear',
				margin : '0 0 0 10',
				handler : 'onClearBtnClick'
			},{
				xtype : 'button',
				text : 'Delete',
				margin : '0 0 0 10',
				handler : 'onDeleteBtnClick'
			} ]
		},
		{
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack:'start'
			},
			items : [{
				xtype : 'fieldcontainer',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 120,
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'State',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					anchor : '20%',
					maxWidth : 200,
//					margin : '0 0 0 10',
//					bind : {
//						store : '{stateList}'
//					},
//					listConfig : {
//						minWidth : 200
//					},
					name : 'state'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Expiry Date',
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : 'expiryDate'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Account',
					anchor : '30%',
					maxWidth:300,
//					margin : '0 0 0 10',
					name : 'account'
				}]
			},{
				xtype : 'fieldcontainer',
				margin : '0 0 0 60',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 110,
					labelSeparator : ''
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					margin : '0 0 0 10',
					name : 'isActive'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Withhold %',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'withhold'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Minimum Contract if any',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'minimumContract'
				},]
			},{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 150,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Outstanding Credit',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'outstandingCredit'
				},]
			}]
		},
		{
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack:'start'
			},
			defaults : {
				labelSeparator : ''
			},
			items : [{
					xtype : 'numberfield',
					fieldLabel : 'Vendor Number',
					labelWidth : 120,
					hideTrigger : true,
//					margin : '0 0 0 10',
					anchor : '20%',
					maxWidth:200,
					name : 'vendorNumber'
				},{
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find Vendor',
					listeners : {
						click : 'onFindVendorBtnClick'
					}
				},{
					xtype : 'tbspacer',
					width : 30
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					labelWidth : 100,
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'tbspacer',
					width : 60
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Vendor2 Number',
					labelWidth : 120,
					hideTrigger : true,
//					margin : '0 0 0 10',
					anchor : '20%',
					maxWidth:200,
					name : 'vendor2Number'
				},{
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find Vendor',
					listeners : {
						click : 'onFindVendorBtnClick'
					}
				},{
					xtype : 'tbspacer',
					width : 30
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Vendor2 Name',
					labelWidth : 100,
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'vendor2Name'
				}]
			},
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			// anchor : '80%',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Updated Userid',
				name : 'updateUser'
			}, {
				xtype : 'tbspacer',
				width : 90
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Update Date',
				name : 'updateDatetime'
			} ]
		},
		{
			xtype : 'grid',
			margin : '10 0 0 0',
			// width : '85%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'Comment',
				dataIndex : 'comment',
				flex : 1,
				minWidth : 350
			}, {
				text : 'By',
				dataIndex : 'by',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'date',
				// flex : 1,
				minWidth : 120
			} ],
			bind : {
				store : '{commentTrustFundList}'
			},
			flex : 1,
			split : true
		},
		{
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack:'center'
			},
			items : [ {
				xtype : 'button',
				text : 'Add / Update',
				handler : 'onAddUpdateBtnClick'//onSaveBtnClick
			}, {
				xtype : 'button',
				text : 'Clear',
				margin : '0 0 0 10',
				handler : 'onClearBtnClick'
			},{
				xtype : 'button',
				text : 'Delete',
				margin : '0 0 0 10',
				handler : 'onDeleteBtnClick'
			} ]
		},
		{
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			labelAlign : 'top',
//			margin : '5 0 0 0',
//			width : '100%',
			height : '20',
			name : 'note'
		},
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			// anchor : '80%',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Updated Userid',
				name : 'updateUser'
			}, {
				xtype : 'tbspacer',
				width : 90
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Update Date',
				name : 'updateDatetime'
			} ]
		}
		]
	}

	]

});