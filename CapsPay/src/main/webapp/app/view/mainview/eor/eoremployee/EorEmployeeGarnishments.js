/**
 * Main's eor - Eor Employee -> Garnishments view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeGarnishments', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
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
	items : [{
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeGarnishmentsForm',
		bodyPadding : 5,
		margin : '5 5',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			pack : 'start'
		},
		items : [{
			xtype : 'grid',
			reference : 'eorEmployeeGarnishmentGrid',
			modelName : 'CapsPay.model.eor.EorEmployeeGarnishment',
			width : '100%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'EorEmployeeGarnishment Id',
				dataIndex : 'eorEmployeeGarnishmentId',
				hidden : true,
				minWidth : 110
			}, {
				text : 'Active',
				dataIndex : 'isActive',
				minWidth : 70
			}, {
				text : 'Priority',
				dataIndex : 'priority',
				minWidth : 90
			}, {
				text : 'Type',
				dataIndex : 'garnishmentType',
				minWidth : 150
			}, {
				text : 'Identifier',
				dataIndex : 'identifier',
				flex : 1,
				minWidth : 180
			}, {
				text : 'Effective Date',
				dataIndex : 'effectiveDate',
				minWidth : 130
			}, {
				text : 'Expiry Date',
				dataIndex : 'expiryDate',
				minWidth : 110
			}, {
				text : 'Outstanding Credit',
				dataIndex : 'outstandingCredit',
				minWidth : 140,
				renderer : function(value) {
					return '$' + value;
				}
			}],
			bind : {
				store : '{eorEmployeeGarnishmentListTab}'
			},
			listeners : {
				itemclick : 'onEorEmployeeGarnishmentGridSelection'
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
			items : [{
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'garnishmentTypeId',
				displayField : 'garnishmentType',
				queryMode : 'local',
				forceSelection : true,
				anchor : '30%',
				maxWidth : 300,
				value : '2',
				margin : '5 0 0 0',
				bind : {
					store : '{garnishmentTypeComboList}'
				},
				reference : 'garnishmentTypeCombo',
				name : 'garnishmentTypeId',
				listeners : {
					change : 'onGarnishTypeComboSelect'
				}
			}, {
				xtype : 'tbspacer',
				width : 200
			}, {
				xtype : 'fieldcontainer',
				margin : '5 0 0 20',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeGarnishment',
					handler : 'onAddUpdateEorEmployeeGarnishmentBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeGarnishmentBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					disabled : true,
					reference : 'deleteEorEmployeeGarnishment',
					handler : 'onDeleteEorEmployeeGarnishmentBtnClick'
				}]
			}]
		},
		// Fieldset in IRS Levy - Start
		{
			// Fieldset in IRS Levy
			xtype : 'fieldset',
			title : 'IRS Levy',
			reference : 'rfIRSLevy',
			margin : '0 0 0 50',
			collapsible : false,
			cls : 'garnishmentTab',
			width : '75%',
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsIRSLevyForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 130,
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'eorEmployeeGarnishment Id',
						hidden : true,
						name : 'eorEmployeeGarnishmentId',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount',
						anchor : '70%'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						width : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						width : 300,
						checked : true,
						reference : 'rfIRSActive',
						name : 'isActive'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						width : 350,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						width : 250,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Expiry Date',
						
						format : Helper.getDefaultDateFormat(),
						width : 250,
						name : 'expiryDate'
					}, 
					{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						disabled : true,
						width : 250,
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						name : 'payCycle'
					},
					 {
						xtype : 'customnumberfield',
						fieldLabel : 'Additional Standard Deduction',
						hideTrigger : true,
						width : 250,
						decimalPrecision : 0,
						name : 'addlStandardDeduction'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Filing Status',
						valueField : 'filingStatus',
						displayField : 'filingStatusDesc',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						width : 350,
						value : '1',
						bind : {
							store : '{filingStatusList}'
						},
						name : 'filingStatus'
					}, {
						xtype : 'datefield',
						fieldLabel : '668-D Received',
						format : Helper.getDefaultDateFormat(),
						width : 250,
						reference : 'irsReceived668D',
						name : 'received668D'
					}, {
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							width : 220,
							hidden : true,
							reference : 'irsVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
							width : 230,
							reference : 'irsVendorNumber',
							name : 'vendorNumber',
							listeners : {
								change : 'onVendorNumberChange',
								specialkey : 'onVendorNumberEnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						width : 300,
						name : 'userId'
					}, {
						xtype : 'textareafield',
						fieldLabel : 'Description',
						width : 350,
						name : 'employeeGanishmentDescription'
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 220,
						labelSeparator : ''
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						width : 450,
						value : '$0',
						reference : 'rfIRSOutstandingCredit',
						name : 'outstandingCredit'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						width : 450,
						margin : '0 0 0 10',
						bind : {
							store : '{garnishmentInactiveReasonList}',
							disabled : '{rfIRSActive.checked}'
						},
						listConfig : {
							minWidth : 350
						},
						reference : 'irsInActiveReason',
						name : 'inactiveReason'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Exempt Amount',
						hidden:true,
						width : 350,
						margin : '5 0 0 10',
						name : 'payPeriodExemptAmount'
					},					 {
						xtype : 'customnumberfield',
						fieldLabel : 'Weekly Exempt Amount',
						width : 350,
						margin : '5 0 0 10',
						name : 'payWeeklyPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Biweekly Exempt Amount',
						width : 350,
						margin : '5 0 0 10',
						name : 'payBiweeklyPeriodExemptAmount'
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Semi- monthly Exempt Amount',
						width : 350,
						margin : '5 0 0 10',
						name : 'paySemiMonthlyPeriodExemptAmount'
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Monthly Exempt Amount',
						width : 350,
						margin : '5 0 0 10',
						name : 'payMonthlyPeriodExemptAmount'
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Annual Exempt Amount',
						width : 350,
						margin : '5 0 0 10',
						name : 'payAnnualPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Final Amount',
						margin : '20 0 0 10',
						width : 350,
						reference : 'irsFinalAmount',
						name : 'finalAmount'
					},{
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						width : 450,
						margin : '5 0 0 10',
						reference : 'irsVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						width : 450,
						margin : '5 0 0 10',
						name : 'updateDatetime'
					}]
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
			cls : 'garnishmentTab',
			width : '80%',
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsChildSupportForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 220,
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'eorEmployeeGarnishment Id',
						hidden : true,
						name : 'eorEmployeeGarnishmentId',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount',
						anchor : '70%'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						width : 280,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						width : 300,
						checked : true,
						reference : 'rfChildSupportActive',
						name : 'isActive'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						width : 340,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'name',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						width : 340,
						bind : {
							store : '{eorGarnishmentStateList}'
						},
						listConfig : {
							minWidth : 200
						},
						name : 'state'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Case Identifier',
						width : 400,
						reference : 'childSupportCaseIdentifier',
						name : 'caseIdentifier'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'FIPS Code',
						width : 400,
						maxLength : 10,
						reference : 'childSupportFIPSCode',
						vtype : 'onlyAlphaNumericChar',
						name : 'fipsCode'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Doc Tracking Id',
						width : 400,
						name : 'docId'
					}, 
					{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						disabled : true,
						width : 340,
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						
						name : 'payCycle'
					}, 
					{
						xtype : 'customnumberfield',
						fieldLabel : 'CCPA Max %',
						decimalPrecision : 4,
						width : 340,
						value : 50,
						allowBlank : false,
						name : 'ccpaMax'
					}, {
						xtype : 'fieldcontainer',
						fieldLabel : 'Exclude From Disposable',
						labelWidth : 220,
						items : [{
							xtype : 'fieldcontainer',
							defaultType : 'checkbox',
							layout : 'hbox',
							items : [{
								boxLabel : 'S125',
								name : 'excludeS125',
								inputValue : 1,
								uncheckedValue : 0
							}, {
								boxLabel : '401K',
								margin : '0 0 0 10',
								name : 'isExclude401K',
								inputValue : 1,
								uncheckedValue : 0
							}]
						}]
					}, {
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							width : 220,
							hidden : true,
							reference : 'childVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 220,
							width : 310,
							reference : 'childVendorNumber',
							name : 'vendorNumber',
							listeners : {
								change : 'onVendorNumberChange',
								specialkey : 'onVendorNumberEnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						width : 420,
						reference : 'childVendorName',
						name : 'vendorName'
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						
						width : 400,
						name : 'userId'
					},  {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						width : 420,
						name : 'updateDatetime'
					} ]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					margin : '0 10 0 0',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 220,
						labelSeparator : ''
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						width : 300,
						value : '$0',
						reference : 'rfChildSupportOutstandingCredit',
						name : 'outstandingCredit'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						anchor : '30%',
						width : 420,
						margin : '0 0 0 10',
						bind : {
							store : '{garnishmentInactiveReasonList}',
							disabled : '{rfChildSupportActive.checked}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'childSupportInActiveReason',
						name : 'inactiveReason'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Expiry Date',
						format : Helper.getDefaultDateFormat(),
						margin : '5 0 0 10',
						width : 340,
						name : 'expiryDate'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Order Identifier',
						margin : '12 0 0 10',
						width : 420,
						reference : 'childSupportOrderIdentifier',
						name : 'orderIdentifier'
					},  {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
							xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						margin : '12 0 0 10',
						hidden : true,
						width : 340,
						name : 'payPeriodAmount'
						},
						{
							xtype : 'customnumberfield',
						fieldLabel : 'Weekly Period Amount',
						margin : '12 0 0 10',
						width : 340,
						allowBlank : false,
						name : 'payWeeklyPeriodAmount'
						},
						{
							xtype : 'customnumberfield',
						fieldLabel : 'Biweekly Period Amount',
						margin : '12 0 0 10',
						width : 340,
						allowBlank : false,
						name : 'payBiweeklyPeriodAmount'
						},
						{
							xtype : 'customnumberfield',
						fieldLabel : 'Semi-Monthly Period Amount',
						margin : '12 0 0 10',
						width : 340,
						allowBlank : false,
						name : 'paySemiMonthlyPeriodAmount'
						},
						{
							xtype : 'customnumberfield',
						fieldLabel : 'Monthly Period Amount',
						margin : '12 0 0 10',
						width : 340,
						allowBlank : false,
						name : 'payMonthlyPeriodAmount'
						},
						{
							xtype : 'customnumberfield',
						fieldLabel : 'Annual Period Amount',
						margin : '12 0 0 10',
						width : 340,
						allowBlank : false,
						name : 'payAnnualPeriodAmount'
					},{
						xtype : 'textareafield',
						fieldLabel : 'Description',
						margin : '12 0 0 10',
						width : 420,
						name : 'employeeGanishmentDescription'
					}]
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
			cls : 'garnishmentTab',
			width : '70%',
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsBankruptcyForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 130,
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'eorEmployeeGarnishment Id',
						hidden : true,
						name : 'eorEmployeeGarnishmentId',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount',
						anchor : '70%'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						width : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						width : 300,
						checked : true,
						reference : 'rfBankruptcyActive',
						name : 'isActive'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						width : 250,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						width : 250,
						name : 'payPeriodAmount'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						hideTrigger : true,
						width : 350,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							width : 220,
							hidden : true,
							reference : 'bankruptcyVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
							hideTrigger : true,
							anchor : '25%',
							width : 230,
							allowBlank : false,
							reference : 'bankruptcyVendorNumber',
							name : 'vendorNumber',
							listeners : {
								change : 'onVendorNumberChange',
								specialkey : 'onVendorNumberEnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						width : 300,
						name : 'userId'
					}, {
						xtype : 'textareafield',
						fieldLabel : 'Description',
						width : 350,
						name : 'employeeGanishmentDescription'
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 130,
						labelSeparator : ''
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						width : 300,
						value : '$0',
						reference : 'bankruptcyOutstandingCredit',
						name : 'outstandingCredit'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						anchor : '30%',
						width : 300,
						margin : '0 0 0 10',
						bind : {
							store : '{garnishmentInactiveReasonList}',
							disabled : '{rfBankruptcyActive.checked}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'bankruptcyInActiveReason',
						name : 'inactiveReason'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Expiry Date',
						margin : '5 0 0 10',
						width : 250,
						name : 'expiryDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Exempt Amount',
						margin : '5 0 0 10',
						width : 250,
						name : 'payPeriodExemptAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						width : 300,
						margin : '5 0 0 10',
						reference : 'bankruptcyVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						width : 300,
						margin : '0 0 0 10',
						name : 'updateDatetime'
					}]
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
			cls : 'garnishmentTab',
			width : '75%',
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsStateForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 220,
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'eorEmployeeGarnishment Id',
						hidden : true,
						name : 'eorEmployeeGarnishmentId',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount',
						anchor : '70%'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						width : 280,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 150,
						name : 'priority'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						width : 20,
						value : '$0',
						reference : 'rfStateOutstandingCredit',
						name : 'outstandingCredit'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						width : 200,
						checked : true,
						reference : 'rfStateActive',
						name : 'isActive'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						width : 350,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Amount Due',
						width : 350,
						allowBlank : false,
						name : 'amountDue'
					},
					{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						disabled : true,
						width : 350,
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						
						name : 'payCycle'
					},
					 {
						xtype : 'customnumberfield',
						fieldLabel : 'Maximum Period %',
						decimalPrecision : 4,
						width : 350,
						allowBlank : false,
						name : 'maxPeriodPercent'
					},{
						xtype : 'numberfield',
						fieldLabel : 'Minimum Wage Multiplier',
						hidden : true,
						width : 330,
						value : 30,
						name : 'minimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Weekly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 330,
						value : 30,
						name : 'weeklyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Biweekly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 330,
						value : 60,
						name : 'biweeklyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Semi-Monthly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 330,
						value : 65,
						name : 'semiMonthlyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Monthly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 330,
						value : 130,
						name : 'monthlyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Annual Minimum Wage Multiplier',
						hideTrigger : true,
						width : 330,
						name : 'annualMinimumWageMultiplier'
						
					}, {
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							width : 220,
							hidden : true,
							reference : 'stateVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 220,
							width : 320,
							reference : 'stateVendorNumber',
							name : 'vendorNumber',
							listeners : {
								change : 'onVendorNumberChange',
								specialkey : 'onVendorNumberEnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						width : 330,
						
						reference : 'stateVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						width : 400,
						name : 'userId'
					},{
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						width : 330,
						
						name : 'updateDatetime'
					}, ]
				}, {
					xtype : 'fieldcontainer',
					
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 200,
						labelSeparator : ''
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'name',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						width : 250,
						margin : '0 0 0 10',
						bind : {
							store : '{eorGarnishmentStateList}'
						},
						listConfig : {
							minWidth : 200
						},
						name : 'state'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						margin : '5 0 0 10',
						width : 400,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						width : 400,
						margin : '5 0 0 10',
						bind : {
							store : '{garnishmentInactiveReasonList}',
							disabled : '{rfStateActive.checked}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'stateInActiveReason',
						name : 'inactiveReason'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Expiry Date',
						format : Helper.getDefaultDateFormat(),
						margin : '5 0 0 10',
						width : 330,
						name : 'expiryDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Exempt Amount',
						margin : '5 0 0 10',
						hidden : true,
						width : 330,
						name : 'payPeriodExemptAmount'
					},  {
						xtype : 'customnumberfield',
						fieldLabel : 'Weekly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payWeeklyPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Biweekly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payBiweeklyPeriodExemptAmount',
					
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Semi-Monthly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'paySemiMonthlyPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Monthly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payMonthlyPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Annual Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payAnnualPeriodExemptAmount'
					},{
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						hidden : true,
						margin : '5 0 0 10',
						width : 330,
						name : 'payPeriodAmount',
						
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Weekly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payWeeklyPeriodAmount',
						
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Biweekly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						
						name : 'payBiweeklyPeriodAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Semi-Monthly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						
						name : 'paySemiMonthlyPeriodAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Monthly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						
						name : 'payMonthlyPeriodAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Annual Period Amount',
						margin : '5 0 0 10',
						width : 330,
						
						name : 'payAnnualPeriodAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'textareafield',
						fieldLabel : 'Description',
						margin : '5 0 0 10',
						width : 420,
						name : 'employeeGanishmentDescription'
					}, ]
				}]
			}]
		},
		// Fieldset in State - end

		/*------------------------------------------*/
		// Fieldset in Other, OTHER_IRS, OTHER_STATE - Start
		{
			// Fieldset for Other, OTHER_IRS, OTHER_STATE
			xtype : 'fieldset',
			title : 'Others',
			reference : 'rfOther',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			cls : 'garnishmentTab',
			width : '78%',
			items : [{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsOtherForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 220,
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'eorEmployeeGarnishment Id',
						hidden : true,
						name : 'eorEmployeeGarnishmentId',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount',
						anchor : '70%'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						width : 250,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						width : 300,
						checked : true,
						reference : 'rfOtherActive',
						name : 'isActive'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						width : 400,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						width : 350,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Amount Due',
						width : 350,
						allowBlank : false,
						name : 'amountDue'
					},
					{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						disabled : true,
						width : 350,
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						name : 'payCycle'
					},
					{
						xtype : 'customnumberfield',
						fieldLabel : 'Maximum Period %',
						decimalPrecision : 4,
						width : 350,
						allowBlank : false,
						name : 'maxPeriodPercent'
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Minimum Wage Multiplier',
						hidden : true,
						width : 350,
						value : 30,
						name : 'minimumWageMultiplier'
						
					},{
						xtype : 'numberfield',
						fieldLabel : 'Weekly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 350,
						value : 30,
						name : 'weeklyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Biweekly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 350,
						value : 60,
						name : 'biweeklyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Semi-Monthly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 350,
						value : 65,
						name : 'semiMonthlyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Monthly Minimum Wage Multiplier',
						hideTrigger : true,
						readOnly: true,
						width : 350,
						value : 130,
						name : 'monthlyMinimumWageMultiplier'
						
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Annual Minimum Wage Multiplier',
						hideTrigger : true,
						width : 350,
						name : 'annualMinimumWageMultiplier'
						
					}, {
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 220,
							width : 220,
							hidden : true,
							reference : 'otherVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 220,
							width : 330,
							reference : 'otherVendorNumber',
							name : 'vendorNumber',
							listeners : {
								change : 'onVendorNumberChange',
								specialkey : 'onVendorNumberEnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						width : 300,
						
						reference : 'otherVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						width : 350,
						name : 'userId'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						width : 300,
						
						name : 'updateDatetime'
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 220,
						labelSeparator : ''
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						width : 300,
						value : '$0',
						reference : 'rfOtherOutstandingCredit',
						name : 'outstandingCredit'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						width : 350,
						margin : '0 0 0 10',
						bind : {
							store : '{garnishmentInactiveReasonList}',
							disabled : '{rfOtherActive.checked}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'otherInActiveReason',
						name : 'inactiveReason'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Expiry Date',
						format : Helper.getDefaultDateFormat(),
						margin : '10 0 0 10',
						width : 350,
						name : 'expiryDate'
					},  {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Exempt Amount',
						margin : '5 0 0 10',
						hidden : true,
						width : 330,
						name : 'payPeriodExemptAmount'
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Weekly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payWeeklyPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Biweekly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payBiweeklyPeriodExemptAmount',
					
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Semi-Monthly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'paySemiMonthlyPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Monthly Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payMonthlyPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Annual Period Exempt Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payAnnualPeriodExemptAmount'
					},{
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						margin : '5 0 0 10',
						hidden : true,
						width : 330,
						name : 'payPeriodAmount',
						
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Weekly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payWeeklyPeriodAmount',
						
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Biweekly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						
						name : 'payBiweeklyPeriodAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Semi-Monthly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'paySemiMonthlyPeriodAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Monthly Period Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payMonthlyPeriodAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Annual Period Amount',
						margin : '5 0 0 10',
						width : 330,
						name : 'payAnnualPeriodAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'textareafield',
						fieldLabel : 'Description',
						margin : '5 0 0 10',
						width : 450,
						name : 'employeeGanishmentDescription'
					} ]
				}]
			}]
		},
		{
			xtype : 'grid',
			reference : 'eorEmployeeGarnishmentNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 0 0 0',
			width : '100%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'Comment',
				dataIndex : 'note',
				flex : 0.5,
				minWidth : 300,
				cellWrap : true
			}, {
				text : 'By',
				dataIndex : 'userId',
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				minWidth : 120
			}],
			bind : {
				store : '{eorEmployeeGarnishmentNoteList}'
			},
			flex : 1,
			split : true,
			listeners : {
				itemclick : 'onEorEmployeeGarnishmentNoteSelection'
			}
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeGarnishmentNoteForm',
			url : 'noteController/saveOrUpdateNote',
			items : [{
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'tbspacer',
					width : 450
				}, {
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeGarnishmentNote',
					handler : 'onAddUpdateEorEmployeeGarnishmentNoteBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeGarnishmentNoteBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					disabled : true,
					reference : 'deleteEorEmployeeGarnishmentNote',
					handler : 'onDeleteEorEmployeeGarnishmentNoteBtnClick'
				}]
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Note Id',
				name : 'textId',
				width : '80%'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Update Count',
				name : 'updateCount',
				width : '80%'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Note',
				labelAlign : 'top',
				minWidth : 900,
				maxWidth : 900,
				allowBlank : false,
				height : '20',
				name : 'note'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'userId'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				}]
			}]
		}]
	}]
});