/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeDeductions', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-deductions',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeedeductionsGrid',
	formReference : 'eoremployeedeductionsForm',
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
		reference : 'eorEmployeeDeductionsForm',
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
				text : 'Priority',
				dataIndex : 'priority',
				// flex : 1,
				minWidth : 90
			}, {
				text : 'Effective Date',
				dataIndex : 'effectiveDate',
//				flex : 1,
				minWidth : 130
			}, {
				text : 'Deduction Type',
				dataIndex : 'deductionType',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Description',
				dataIndex : 'description',
				 flex : 1,
				minWidth : 180
			}, {
				text : 'Client Name',
				dataIndex : 'clientName',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Amt/Pct',
				dataIndex : 'amtPct',
				// flex : 1,
				minWidth : 90
			},{
				text : 'YTD Limit',
				dataIndex : 'ytdLimit',
				// flex : 1,
				minWidth : 90
			},{
				text : 'Monthly Limit',
				dataIndex : 'monthlyLimit',
				// flex : 1,
				minWidth : 100
			},{
				text : 'Active',
				dataIndex : 'active',
				// flex : 1,
				minWidth : 70
			} ],
			bind : {
				store : '{deductionList}'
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
			anchor : '100%',
			layout : {
				type : 'hbox',
				pack:'start'
			},
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Deduction Type',
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				labelWidth : 150,
				forceSelection : true,
				anchor : '30%',
				maxWidth:300,
				margin : '5 0 0 0',
//				bind : {
//					store : '{deductionTypeList}'
//				},
				name : 'deductionType'
			},{
				xtype : 'customtextfield',
				fieldLabel : 'Description',
				labelWidth : 100,
				margin : '5 0 0 10',
				anchor : '40%',
				maxWidth:300,
				name : 'description'
			}]
		},
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : {
				type : 'hbox',
				pack:'start'
			},
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				labelWidth : 150,
				anchor : '30%',
				maxWidth:300,
				format : Helper.getDefaultDateFormat(),
				value : new Date(),
//				margin : '0 0 0 10',
				name : 'effectiveDate'
			},{
				xtype : 'numberfield',
				fieldLabel : 'Priority',
				labelWidth : 100,
				hideTrigger : true,
				margin : '0 0 0 10',
				anchor : '25%',
				maxWidth:200,
				name : 'priority'
			},
			{
				xtype : 'tbspacer',
				width : 80
			},
			{
				xtype : 'checkbox',
				fieldLabel : 'Restrict to Client',
				inputValue : 1,
				uncheckedValue : 0,
				labelWidth : 120,
				margin : '0 0 0 10',
				anchor : '20%',
				maxWidth:150,
				reference : 'rfRestrictToClient',
				name : 'restricttoClient'
			}]
		},
		{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Client List',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			labelWidth : 120,
			labelAlign : 'top',
			forceSelection : true,
			anchor : '40%',
			maxWidth:400,
//			margin : '5 0 0 0',
			bind : {
//				store : '{clientList}'
				hidden : '{!rfRestrictToClient.checked}'
			},
			name : 'client'
		},
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : {
				type : 'hbox',
				pack:'start'
			},
			items : [{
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
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
					anchor : '30%',
					maxWidth:300,
					checked : true,
					reference : 'rfDeductionActive',
//					margin : '0 0 0 10',
					name : 'isActive'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Calculate On',
					valueField : 'calcOnValue',
					displayField : 'calcOnDescription',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth:300,
//					margin : '0 0 0 20',
					bind : {
						store : '{deductionCalcOnList}'
					},
					name : 'calcOn'
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'When to deduct',
					valueField : 'whentoDeduct',
					displayField : 'whentoDeductDesc',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth:300,
//					margin : '0 0 0 20',
					bind : {
						store : '{deductionWhentoDeductList}'
					},
					name : 'whentoDeduct'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Cap Lifetime Amount',
					hideTrigger : true,
//					margin : '0 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'capLifetimeAmount'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Cap Month Amount',
					hideTrigger : true,
//					margin : '0 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'capMonthAmount'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Employer Match Amount',
					hideTrigger : true,
//					margin : '0 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'employerMatchAmount'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Bank Account',
					hideTrigger : true,
//					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'bankAccount'
				}]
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
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Inactive Reason',
					valueField : 'inactive',
					displayField : 'inactiveDescription',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					bind : {
						store : '{deductionInactiveReasonList}',
						disabled : '{rfDeductionActive.checked}'
					},
					name : 'inactiveReason'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Calculate By',
					valueField : 'calcByValue',
					displayField : 'calcByDescription',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth:300,
					margin : '5 0 0 10',
					bind : {
						store : '{deductionCalcByList}'
					},
					name : 'calcBy'
				},{
					xtype : 'numberfield',
					fieldLabel : 'Net Check Minimum',
					hideTrigger : true,
					margin : '5 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'netCheckMinimum'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Cap YTD Amount',
					hideTrigger : true,
					margin : '5 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'capYTDAmount'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Cap Check Amount',
					hideTrigger : true,
					margin : '5 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'capCheckAmount'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Employer Match Percent',
					hideTrigger : true,
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'employerMatchPercent'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Bank Account',
					hideTrigger : true,
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'bankAccount'
				}]
			},{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 170,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'numberfield',
					fieldLabel : 'Amount / Percentage',
					hideTrigger : true,
					margin : '0 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'amtPct'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Zero Net Check',
					inputValue : 1,
					uncheckedValue : 0,
					anchor : '30%',
					maxWidth:300,
					reference : 'rfZeroNetCheck',
					margin : '5 0 0 10',
					name : 'zeroNetCheck'
				},{
					xtype : 'numberfield',
					fieldLabel : 'Cap YTD Catch-up Amount',
					hideTrigger : true,
					margin : '5 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'capYTDCatchupAmount'
				},{
					xtype : 'numberfield',
					fieldLabel : 'Cap Work Period Amount',
					hideTrigger : true,
					margin : '5 0 0 10',
					anchor : '25%',
					maxWidth:250,
					name : 'capWorkPeriodAmount'
				}]
			}]
		},
		{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Union',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			labelWidth : 150,
			forceSelection : true,
			anchor : '40%',
			maxWidth:400,
			bind : {
//				store : '{unionList}'
			},
			name : 'union'
		},
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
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
					labelWidth : 150,
					hideTrigger : true,
//					margin : '0 0 0 10',
					anchor : '25%',
					maxWidth:250,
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
					labelWidth : 150,
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'vendorName'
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
				store : '{deductionCommentList}'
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