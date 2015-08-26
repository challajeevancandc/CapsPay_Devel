/**
 * Main's eor - Eor Employee -> Garnishments view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeGarnishments', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-garnishments',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeegarnishmentsGrid',
	formReference : 'eoremployeegarnishmentsForm',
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
		reference : 'eorEmployeeGarnishmentsForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
//			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'grid',
			// margin : '5 0 0 0',
			 width : '100%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'Active',
				dataIndex : 'isActive',
				// flex : 1,
				minWidth : 70
			}, {
				text : 'Priority',
				dataIndex : 'priority',
				// flex : 1,
				minWidth : 90
			}, {
				text : 'Type',
				dataIndex : 'type',
				// flex : 1,
				minWidth : 90
			}, {
				text : 'Identifier',
				dataIndex : 'identifier',
				flex : 1,
				minWidth : 230
			}, {
				text : 'Effective Date',
				dataIndex : 'effectiveDate',
				// flex : 1,
				minWidth : 130
			}, {
				text : 'Expiry Date',
				dataIndex : 'expiryDate',
				// flex : 1,
				minWidth : 110
			}, {
				text : 'Outstanding Credit',
				dataIndex : 'outstandingCredit',
				// flex : 1,
				minWidth : 140
			} ],
			bind : {
				store : '{garnishmentsList}'
			},
			flex : 1,
			split : true
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : {
				type : 'hbox',
				align : 'stretch',
				pack : 'center'
			},
			// defaults : {
			// labelWidth : 150,
			// labelSeparator : ''
			// },
			items : [ {
				xtype : 'tbspacer',
				width : 50
			},{
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'garnishType',
				displayField : 'garnishTypeDesc',
				queryMode : 'local',
				forceSelection : true,
				anchor : '30%',
				maxWidth : 300,
				value : 'IRS_LEVY',
				margin : '5 0 0 0',
				bind : {
					store : '{garnishmentTypeList}'
				},
				name : 'accountType',
				listeners : {
					select : 'onGarnishTypeComboSelect'
				}
			},
			{
				xtype : 'tbspacer',
				width : 200
			},
			{
				xtype : 'fieldcontainer',
				margin : '5 0 0 20',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [ {
					xtype : 'button',
					text : 'Add / Update',
					handler : 'onAddUpdateBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					handler : 'onDeleteBtnClick'
				} ]
			} ]
		}, 
		// Fieldset in IRS Levy - Start
		{
			// Fieldset in IRS Levy
			xtype : 'fieldset',
			title : 'IRS Levy',
			reference : 'rfIRSLevy',
//			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			width : '70%',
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
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'numberfield',
					fieldLabel : 'Priority',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '20%',
					maxWidth:200,
					name : 'Priority'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					reference : 'rfIRSActive',
					name : 'isActive'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Identifier',
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:400,
					name : 'identifier'
				},{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : 'effectiveDate'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Exempt Amount',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'exemptAmount'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Pay Cycle',
					valueField : 'idPay',
					displayField : 'valuePay',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{garnishmentPayCycleList}'
					},
					value : 'W',
					name : 'payCycle'
				},{
					xtype : 'numberfield',
					fieldLabel : 'Additional Standard Deduction',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'additionalStandardDeduction'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Filing Status',
					valueField : 'filingStatus',
					displayField : 'filingStatusDesc',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{filingStatusList}'
					},
					name : 'filingStatus'
				},{
					xtype : 'datefield',
					fieldLabel : '668-D Received',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : '668dReceived'
				},{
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
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
//							margin : '0 0 0 10',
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
						}]
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth:300,
//						margin : '0 0 0 10',
						name : 'updateUser'
					}]
			},{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Outstanding Credit',
					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'outstandingCredit'
				},{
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
						store : '{garnishmentInactiveReasonList}',
						disabled : '{rfIRSActive.checked}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'inactiveReason'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'datefield',
					fieldLabel : 'Expiry Date',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'expiryDate'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Final Amount',
					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'finalAmount'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		},
		// Fieldset in IRS Levy - end
		
		/*------------------------------------------*/
		// Fieldset in Child Support - Start
		{
			// Fieldset in Child Support
			xtype : 'fieldset',
			title : 'Child Support',
			reference : 'rfChildSupport',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			width : '70%',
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
					xtype : 'numberfield',
					fieldLabel : 'Priority',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '20%',
					maxWidth:200,
					name : 'Priority'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					reference : 'rfChildSupportActive',
					name : 'isActive'
				},{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : 'effectiveDate'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'State',
					valueField : 'state',
					displayField : 'name',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{stateList}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'state'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Case Identifier',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'caseIdentifier'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Doc Tracking Id',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'docTrackingId'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Pay Cycle',
					valueField : 'idPay',
					displayField : 'valuePay',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{garnishmentPayCycleList}'
					},
					value : 'W',
					name : 'payCycle'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'CCPA Max %',
//					margin : '5 0 0 0',
					anchor : '30%',
					decimalPrecision:4,
					maxWidth:300,
					name : 'ccpaMax'
				},
				{
					xtype : 'fieldcontainer',
					fieldLabel : 'Exclude From Disposable',
					labelWidth : 150,
					layout : 'hbox',
					items : [ {
						xtype : 'fieldcontainer',
						defaultType : 'checkbox',
						layout : 'hbox',
						items : [ {
							boxLabel : 'S125',
							name : 'excludeDisposable',
							inputValue : 1
						}, {
							boxLabel : '401K',
							margin : '0 0 0 10',
							name : 'excludeDisposable',
							inputValue : 2
						} ]
					},]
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
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
//							margin : '0 0 0 10',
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
						}]
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth:300,
//						margin : '0 0 0 10',
						name : 'updateUser'
					}]
			},{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Outstanding Credit',
					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'outstandingCredit'
				},{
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
						store : '{garnishmentInactiveReasonList}',
						disabled : '{rfChildSupportActive.checked}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'inactiveReason'
				},{
					xtype : 'datefield',
					fieldLabel : 'Expiry Date',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'expiryDate'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Order Identifier',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'orderIdentifier'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Period Amount',
					margin : '6 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'periodAmount'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					anchor : '30%',
					maxWidth:300,
					margin : '6 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		},
		// Fieldset in Child Support - end
		
		/*------------------------------------------*/
		// Fieldset in Bankruptcy - Start
		{
			// Fieldset in Bankruptcy
			xtype : 'fieldset',
			title : 'Bankruptcy',
			reference : 'rfBankruptcy',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			width : '70%',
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
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'numberfield',
					fieldLabel : 'Priority',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '20%',
					maxWidth:200,
					name : 'Priority'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					reference : 'rfBankruptcyActive',
					name : 'isActive'
				},{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : 'effectiveDate'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Period Amount',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'periodAmount'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Identifier',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:400,
					name : 'identifier'
				},{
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
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
							hideTrigger : true,
//							margin : '0 0 0 10',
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
						}]
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth:300,
//						margin : '0 0 0 10',
						name : 'updateUser'
					}]
			},{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Outstanding Credit',
					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'outstandingCredit'
				},{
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
						store : '{garnishmentInactiveReasonList}',
						disabled : '{rfBankruptcyActive.checked}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'inactiveReason'
				},{
					xtype : 'datefield',
					fieldLabel : 'Expiry Date',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'expiryDate'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Final Amount',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'finalAmount'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					anchor : '30%',
					maxWidth:300,
					margin : '5 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		},
		// Fieldset in Bankruptcy - end
		
		/*------------------------------------------*/
		// Fieldset in State - Start
		{
			// Fieldset in State
			xtype : 'fieldset',
			title : 'State',
			reference : 'rfState',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			width : '70%',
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
					xtype : 'numberfield',
					fieldLabel : 'Priority',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '20%',
					maxWidth:200,
					name : 'Priority'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Outstanding Credit',
//					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'outstandingCredit'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					reference : 'rfStateActive',
					name : 'isActive'
				},{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : 'effectiveDate'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Amount Due',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'amountDue'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Pay Cycle',
					valueField : 'idPay',
					displayField : 'valuePay',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{garnishmentPayCycleList}'
					},
					value : 'W',
					name : 'payCycle'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Maximum Period %',
//					margin : '5 0 0 0',
					anchor : '30%',
					decimalPrecision:4,
					maxWidth:300,
					name : 'ccpaMax'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Minimum Wage Multiplier',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'minimumWageMultiplier'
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
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
//							margin : '0 0 0 10',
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
						}]
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth:300,
//						margin : '0 0 0 10',
						name : 'updateUser'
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
					fieldLabel : 'State',
					valueField : 'state',
					displayField : 'value',
					queryMode : 'name',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
					margin : '0 0 0 10',
					bind : {
						store : '{stateList}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'state'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Identifier',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'identifier'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Inactive Reason',
					valueField : 'inactive',
					displayField : 'inactiveDescription',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth:300,
					margin : '5 0 0 10',
					bind : {
						store : '{garnishmentInactiveReasonList}',
						disabled : '{rfStateActive.checked}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'inactiveReason'
				},{
					xtype : 'datefield',
					fieldLabel : 'Expiry Date',
					margin : '7 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'expiryDate'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Period Exempt Amount',
					margin : '6 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'periodExemptAmount'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Period Amount',
					margin : '6 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'periodAmount'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					anchor : '30%',
					maxWidth:300,
					margin : '6 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		},
		// Fieldset in State - end
		
		/*------------------------------------------*/
		// Fieldset in Other, OTHER_IRS, OTHER_STATE - Start
		{
			// Fieldset for Other, OTHER_IRS, OTHER_STATE
			xtype : 'fieldset',
			title : 'Other',
			reference : 'rfOther',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			width : '70%',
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
					xtype : 'numberfield',
					fieldLabel : 'Priority',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '20%',
					maxWidth:200,
					name : 'Priority'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					reference : 'rfOtherActive',
					name : 'isActive'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Identifier',
//					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'identifier'
				},{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : 'effectiveDate'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Amount Due',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'amountDue'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Pay Cycle',
					valueField : 'idPay',
					displayField : 'valuePay',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{garnishmentPayCycleList}'
					},
					value : 'W',
					name : 'payCycle'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Maximum Period %',
//					margin : '5 0 0 0',
					anchor : '30%',
					decimalPrecision:4,
					maxWidth:300,
					name : 'ccpaMax'
				},
				{
					xtype : 'numberfield',
					fieldLabel : 'Minimum Wage Multiplier',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'minimumWageMultiplier'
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
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
//							margin : '0 0 0 10',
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
						}]
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth:300,
//						margin : '0 0 0 10',
						name : 'updateUser'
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
					xtype : 'displayfield',
					fieldLabel : 'Outstanding Credit',
					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'outstandingCredit'
				},{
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
						store : '{garnishmentInactiveReasonList}',
						disabled : '{rfOtherActive.checked}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'inactiveReason'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'datefield',
					fieldLabel : 'Expiry Date',
					margin : '7 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'expiryDate'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Period Exempt Amount',
					margin : '6 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'periodExemptAmount'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Period Amount',
					margin : '6 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'periodAmount'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					anchor : '30%',
					maxWidth:300,
					margin : '6 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		},
		// Fieldset in Other, OTHER_IRS, OTHER_STATE - end
		
		/*------------------------------------------*/
		// Fieldset in Credit - Start
		{
			// Fieldset in Credit
			xtype : 'fieldset',
			title : 'Credit',
			reference : 'rfCredit',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			width : '70%',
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
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					reference : 'rfCreditActive',
					name : 'isActive'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Identifier',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'identifier'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Credit',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'credit'
				},{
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
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
							hideTrigger : true,
//							margin : '0 0 0 10',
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
						}]
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth:300,
//						margin : '0 0 0 10',
						name : 'updateUser'
					}]
			},{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : 'effectiveDate'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Garnishment Type',
					valueField : 'garnishType',
					displayField : 'garnishTypeDesc',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth:300,
					margin : '5 0 0 10',
					bind : {
						store : '{granishmentTypeList}'
					},
					name : 'granishmentType'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					anchor : '30%',
					maxWidth:300,
					margin : '5 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		},
		// Fieldset in Credit - end
		
		/*------------------------------------------*/
		// Fieldset in Spousal Support - Start
		{
			// Fieldset in Spousal Support
			xtype : 'fieldset',
			title : 'Spousal Support',
			reference : 'rfSpousalSupport',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			width : '70%',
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
					xtype : 'numberfield',
					fieldLabel : 'Priority',
					hideTrigger : true,
//					margin : '5 0 0 0',
					anchor : '20%',
					maxWidth:200,
					name : 'Priority'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Active',
					inputValue : 1,
					uncheckedValue : 0,
//					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					reference : 'rfSpousalSupportActive',
					name : 'isActive'
				},{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : 'effectiveDate'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'State',
					valueField : 'state',
					displayField : 'name',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{stateList}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'state'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Case Identifier',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'caseIdentifier'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Doc Tracking Id',
//					margin : '5 0 0 0',
					anchor : '30%',
					maxWidth:300,
					name : 'docTrackingId'
				},{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Pay Cycle',
					valueField : 'idPay',
					displayField : 'valuePay',
					queryMode : 'local',
					forceSelection : true,
					anchor : '30%',
					maxWidth : 300,
//					margin : '5 0 0 0',
					bind : {
						store : '{garnishmentPayCycleList}'
					},
					value : 'W',
					name : 'payCycle'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'CCPA Max %',
//					margin : '5 0 0 0',
					anchor : '30%',
					decimalPrecision:4,
					maxWidth:300,
					name : 'ccpaMax'
				},
				{
					xtype : 'fieldcontainer',
					fieldLabel : 'Exclude From Disposable',
					labelWidth : 150,
					layout : 'hbox',
					items : [ {
						xtype : 'fieldcontainer',
						defaultType : 'checkbox',
						layout : 'hbox',
						items : [ {
							boxLabel : 'S125',
							name : 'excludeDisposable',
							inputValue : 1
						}, {
							boxLabel : '401K',
							margin : '0 0 0 10',
							name : 'excludeDisposable',
							inputValue : 2
						} ]
					},]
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
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
//							margin : '0 0 0 10',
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
						}]
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth:300,
//						margin : '0 0 0 10',
						name : 'updateUser'
					}]
			},{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack:'start'
				},
				defaults : {
					labelWidth : 130,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Outstanding Credit',
					margin : '0 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'outstandingCredit'
				},{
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
						store : '{garnishmentInactiveReasonList}',
						disabled : '{rfSpousalSupportActive.checked}'
					},
					listConfig : {
						 minWidth : 200
					},
					name : 'inactiveReason'
				},{
					xtype : 'datefield',
					fieldLabel : 'Expiry Date',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'expiryDate'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Order Identifier',
					margin : '5 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'orderIdentifier'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'customnumberfield',
					fieldLabel : 'Period Amount',
					margin : '6 0 0 10',
					anchor : '30%',
					maxWidth:300,
					name : 'periodAmount'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden',
					margin : '0 0 0 10'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					anchor : '30%',
					maxWidth:300,
					margin : '6 0 0 10',
					name : 'vendorName'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth:300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		},
		// Fieldset in Spousal Support - end
		
		
		{
			xtype : 'grid',
			margin : '10 0 0 0',
			 width : '100%',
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
				store : '{commentGarnishmentsList}'
			},
			flex : 1,
			split : true
		}, {
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack : 'center'
			},
			items : [ {
				xtype : 'tbspacer',
				width : 450
			},{
				xtype : 'button',
				text : 'Add / Update',
				handler : 'onAddUpdateBtnClick'// onSaveBtnClick
			}, {
				xtype : 'button',
				text : 'Clear',
				margin : '0 0 0 10',
				handler : 'onClearBtnClick'
			}, {
				xtype : 'button',
				text : 'Delete',
				margin : '0 0 0 10',
				handler : 'onDeleteBtnClick'
			} ]
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			labelAlign : 'top',
			// margin : '5 0 0 0',
			 width : '100%',
			height : '20',
			name : 'note'
		}, {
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
		} ]
	}

	]

});