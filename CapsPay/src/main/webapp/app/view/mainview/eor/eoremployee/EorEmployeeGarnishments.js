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
			// align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'grid',
			reference : 'eorEmployeeGarnishmentGrid',
			modelName : 'CapsPay.model.eor.EorEmployeeGarnishment',
			// margin : '5 0 0 0',
			width : '100%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'EorEmployeeGarnishment Id',
				dataIndex : 'eorEmployeeGarnishmentId',
				// flex : 1,
				hidden : true,
				minWidth : 110
			},{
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
				dataIndex : 'garnishmentType',
				// flex : 1,
				minWidth : 150
			}, {
				text : 'Identifier',
				dataIndex : 'identifier',
				flex : 1,
				minWidth : 180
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
				minWidth : 140,
				renderer : function(value) {
					return '$'+value;
				}
			} ],
			bind : {
				store : '{eorEmployeeGarnishmentListTab}'
			},
			listeners : {
				itemclick : 'onEorEmployeeGarnishmentGridSelection'
			},
			flex : 1,
			split : true
		}, /*{
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeGarnishmentForm',
			url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
			items : [*/{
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
				items : [ {
					xtype : 'button',
					text : 'Add / Update',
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
				} ]
			} ]
		},
		// Fieldset in IRS Levy - Start
		{
			// Fieldset in IRS Levy
			xtype : 'fieldset',
			title : 'IRS Levy',
			reference : 'rfIRSLevy',
			// hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			cls : 'garnishmentTab',
			width : '70%',
			
			items : [ {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsIRSLevyForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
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
					items : [ {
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
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						// margin : '5 0 0 0',
						maxWidth : 300,
						checked : true,
						reference : 'rfIRSActive',
						name : 'isActive'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						// margin : '5 0 0 0',
						maxWidth : 400,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						// margin : '5 0 0 0',
						maxWidth : 250,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Exempt Amount',
						// margin : '5 0 0 0',
						maxWidth : 250,
						name : 'amountDue'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						forceSelection : true,
						maxWidth : 250,
						// margin : '5 0 0 0',
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						allowBlank : false,
						value : 'W',
						name : 'payCycle'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Additional Standard Deduction',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 250,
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
						maxWidth : 400,
						value : '1',
						// margin : '5 0 0 0',
						bind : {
							store : '{filingStatusList}'
						},
						name : 'filingStatus'
					}, {
						xtype : 'datefield',
						fieldLabel : '668-D Received',
						// margin : '5 0 0 0',
						format : Helper.getDefaultDateFormat(),
						maxWidth : 250,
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
						items : [ {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'irsVendorId',
							name : 'vendorId'
						},{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 230,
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
						} ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'userId'
					},{
						xtype : 'textareafield',
						fieldLabel : 'Description',
						// margin : '5 0 0 10',
						maxWidth : 350,
						name : 'employeeGanishmentDescription'
					} ]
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
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						maxWidth : 300,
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
						maxWidth : 300,
						margin : '0 0 0 10',
						bind : {
							store : '{garnishmentInactiveReasonList}',
							disabled : '{rfIRSActive.checked}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'irsInActiveReason',
						name : 'inactiveReason'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Expiry Date',
						margin : '10 0 0 10',
						format : Helper.getDefaultDateFormat(),
						maxWidth : 250,
						name : 'expiryDate'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Final Amount',
						margin : '20 0 0 10',
						maxWidth : 250,
						reference : 'irsFinalAmount',
						name : 'finalAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						maxWidth : 300,
						margin : '5 0 0 10',
						reference : 'irsVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						maxWidth : 300,
						margin : '5 0 0 10',
						name : 'updateDatetime'
					} ]
				} ]
			} ]
		},
		// Fieldset in IRS Levy - end

		/*------------------------------------------*/
		// Fieldset in Child Support - Start
		{
			// Fieldset in Child Support
			xtype : 'fieldset',
			title : 'Support',
			reference : 'rfChildSupport',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			cls : 'garnishmentTab',
			width : '70%',
			items : [ {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsChildSupportForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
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
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						// margin : '5 0 0 0',
						maxWidth : 250,
						checked : true,
						reference : 'rfChildSupportActive',
						name : 'isActive'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						// margin : '5 0 0 0',
						maxWidth : 270,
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
						maxWidth : 270,
						// margin : '5 0 0 0',
						bind : {
							store : '{stateList}'
						},
						listConfig : {
							minWidth : 200
						},
						name : 'state'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Case Identifier',
						// margin : '5 0 0 0',
						maxWidth : 300,
						reference : 'childSupportCaseIdentifier',
						name : 'caseIdentifier'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Doc Tracking Id',
						// margin : '5 0 0 0',
						maxWidth : 300,
						name : 'docId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						maxWidth : 270,
						// margin : '5 0 0 0',
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						value : 'W',
						name : 'payCycle'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'CCPA Max %',
						// margin : '5 0 0 0',
						decimalPrecision : 4,
						maxWidth : 270,
						allowBlank : false,
						name : 'ccpaMax'
					}, {
						xtype : 'fieldcontainer',
						fieldLabel : 'Exclude From Disposable',
						labelWidth : 150,
						items : [ {
							xtype : 'fieldcontainer',
							defaultType : 'checkbox',
							layout : 'hbox',
							items : [ {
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
							} ]
						} ]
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
						items : [ {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'childVendorId',
							name : 'vendorId'
						},{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
							// margin : '0 0 0 10',
							maxWidth : 250,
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
						} ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'userId'
					},{
						xtype : 'textareafield',
						fieldLabel : 'Description',
						// margin : '5 0 0 10',
						maxWidth : 350,
						name : 'employeeGanishmentDescription'
					} ]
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
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						maxWidth : 300,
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
						maxWidth : 300,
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
						maxWidth : 250,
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
						maxWidth : 300,
						reference : 'childSupportOrderIdentifier',
						name : 'orderIdentifier'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						margin : '12 0 0 10',
						maxWidth : 250,
						allowBlank : false,
						name : 'payPeriodAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						maxWidth : 300,
						margin : '15 0 0 10',
						reference : 'childVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						maxWidth : 300,
						margin : '6 0 0 10',
						name : 'updateDatetime'
					} ]
				} ]
			} ]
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
			items : [ {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsBankruptcyForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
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
						// margin : '5 0 0 0',
						maxWidth : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						// margin : '5 0 0 0',
						maxWidth : 300,
						checked : true,
						reference : 'rfBankruptcyActive',
						name : 'isActive'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						// margin : '5 0 0 0',
						maxWidth : 250,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						// margin : '5 0 0 0',
						maxWidth : 250,
						name : 'payPeriodAmount'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 400,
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
						items : [ {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'bankruptcyVendorId',
							name : 'vendorId'
						},{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
							hideTrigger : true,
							// margin : '0 0 0 10',
							anchor : '25%',
							maxWidth : 230,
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
						} ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						anchor : '30%',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'userId'
					},{
						xtype : 'textareafield',
						fieldLabel : 'Description',
						// margin : '5 0 0 10',
						maxWidth : 350,
						name : 'employeeGanishmentDescription'
					} ]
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
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						maxWidth : 300,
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
						maxWidth : 300,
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
						maxWidth : 250,
						name : 'expiryDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Exempt Amount',
						margin : '5 0 0 10',
						maxWidth : 250,
						name : 'finalAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						maxWidth : 300,
						margin : '5 0 0 10',
						reference : 'bankruptcyVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						maxWidth : 300,
						margin : '0 0 0 10',
						name : 'updateDatetime'
					} ]
				} ]
			} ]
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
			width : '70%',
			items : [ {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsStateForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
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
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						// margin : '0 0 0 10',
						maxWidth : 300,
						value : '$0',
						reference : 'rfStateOutstandingCredit',
						name : 'outstandingCredit'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						// margin : '5 0 0 0',
						maxWidth : 300,
						checked : true,
						reference : 'rfStateActive',
						name : 'isActive'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						// margin : '5 0 0 0',
						maxWidth : 260,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Amount Due',
						// margin : '5 0 0 0',
						maxWidth : 260,
						allowBlank : false,
						name : 'amountDue'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						maxWidth : 260,
						// margin : '5 0 0 0',
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						value : 'W',
						name : 'payCycle'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Maximum Period %',
						// margin : '5 0 0 0',
						decimalPrecision : 4,
						maxWidth : 260,
						allowBlank : false,
						name : 'maxPeriodPercent'
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Minimum Wage Multiplier',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 260,
						name : 'minimumWageMultiplier'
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
						items : [ {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'stateVendorId',
							name : 'vendorId'
						},{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
							// margin : '0 0 0 10',
							maxWidth : 240,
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
						} ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'userId'
					},{
						xtype : 'textareafield',
						fieldLabel : 'Description',
						// margin : '5 0 0 10',
						maxWidth : 350,
						name : 'employeeGanishmentDescription'
					} ]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'name',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						maxWidth : 220,
						margin : '0 0 0 10',
						bind : {
							store : '{stateList}'
						},
						listConfig : {
							minWidth : 200
						},
						name : 'state'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						margin : '5 0 0 10',
						maxWidth : 300,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						maxWidth : 300,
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
						maxWidth : 260,
						name : 'expiryDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Exempt Amount',
						margin : '5 0 0 10',
						maxWidth : 260,
						name : 'payPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						margin : '5 0 0 10',
						maxWidth : 260,
						allowBlank : false,
						name : 'payPeriodAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						maxWidth : 300,
						margin : '15 0 0 10',
						reference : 'stateVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						maxWidth : 300,
						margin : '5 0 0 10',
						name : 'updateDatetime'
					} ]
				} ]
			} ]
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
			cls : 'garnishmentTab',
			width : '70%',
			items : [ {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsOtherForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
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
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						// margin : '5 0 0 0',
						maxWidth : 300,
						checked : true,
						reference : 'rfOtherActive',
						name : 'isActive'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						// margin : '5 0 0 10',
						maxWidth : 300,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						// margin : '5 0 0 0',
						maxWidth : 260,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Amount Due',
						// margin : '5 0 0 0',
						maxWidth : 260,
						allowBlank : false,
						name : 'amountDue'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						maxWidth : 260,
						// margin : '5 0 0 0',
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						value : 'W',
						name : 'payCycle'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Maximum Period %',
						// margin : '5 0 0 0',
						decimalPrecision : 4,
						maxWidth : 260,
						allowBlank : false,
						name : 'maxPeriodPercent'
					}, {
						xtype : 'numberfield',
						fieldLabel : 'Minimum Wage Multiplier',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 260,
						name : 'minimumWageMultiplier'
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
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'otherVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
							// margin : '0 0 0 10',
							maxWidth : 240,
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
						} ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'userId'
					},{
						xtype : 'textareafield',
						fieldLabel : 'Description',
						// margin : '5 0 0 10',
						maxWidth : 350,
						name : 'employeeGanishmentDescription'
					} ]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						maxWidth : 300,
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
						maxWidth : 300,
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
						maxWidth : 260,
						name : 'expiryDate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Exempt Amount',
						margin : '5 0 0 10',
						maxWidth : 260,
						name : 'payPeriodExemptAmount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						margin : '5 0 0 10',
						maxWidth : 260,
						allowBlank : false,
						name : 'payPeriodAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						maxWidth : 300,
						margin : '20 0 0 10',
						reference : 'otherVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						maxWidth : 300,
						margin : '5 0 0 10',
						name : 'updateDatetime'
					} ]
				} ]
			} ]
		},
		// Fieldset in Other, OTHER_IRS, OTHER_STATE - end
		
		/*------------------------------------------*/
		// Fieldset in Credit - Start
		/*{
			// Fieldset in Credit
			xtype : 'fieldset',
			title : 'Credit',
			reference : 'rfCredit',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			cls : 'garnishmentTab',
			width : '70%',
			items : [ {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsCreditForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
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
					items : [ {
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
					},{
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						// margin : '5 0 0 0',
						maxWidth : 300,
						checked : true,
						reference : 'rfCreditActive',
						name : 'isActive'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Identifier',
						// margin : '5 0 0 0',
						maxWidth : 300,
						allowBlank : false,
						name : 'identifier'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Credit',
						// margin : '5 0 0 0',
						maxWidth : 250,
						allowBlank : false,
						name : 'creditAmount'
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
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'creditVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 130,
							hideTrigger : true,
							// margin : '0 0 0 10',
							maxWidth : 230,
							reference : 'creditVendorNumber',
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
						} ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'userId'
					} ]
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
					items : [ {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						margin : '0 0 0 10',
						maxWidth : 250,
						format : Helper.getDefaultDateFormat(),
						value : new Date(),
						allowBlank : false,
						name : 'effectiveDate'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Garnishment Type',
						valueField : 'garnishmentTypeId',
						displayField : 'garnishmentType',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						maxWidth : 300,
						margin : '5 0 0 10',
						bind : {
							store : '{creditGarnishmentTypeComboList}'
						},
						name : 'creditGarnishmentTypeId'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						maxWidth : 300,
						margin : '5 0 0 10',
						reference : 'creditVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						maxWidth : 300,
						margin : '0 0 0 10',
						name : 'updateDatetime'
					} ]
				} ]
			} ]
		},*/
		// Fieldset in Credit - end

		/*------------------------------------------*/
		// Fieldset in Spousal Support - Start
		/*{
			// Fieldset in Spousal Support
			xtype : 'fieldset',
			title : 'Spousal Support',
			reference : 'rfSpousalSupport',
			hidden : true,
			margin : '0 0 0 50',
			collapsible : false,
			cls : 'garnishmentTab',
			width : '70%',
			items : [ {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeGarnishmentsSpousalSupportForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeGarnishment',
				
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [ {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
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
					},{
						xtype : 'customnumberfield',
						fieldLabel : 'Priority',
						hideTrigger : true,
						// margin : '5 0 0 0',
						maxWidth : 200,
						decimalPrecision : 0,
						minValue : 1,
						maxValue : 100,
						name : 'priority'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						// margin : '5 0 0 0',
						maxWidth : 300,
						checked : true,
						reference : 'rfSpousalSupportActive',
						name : 'isActive'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Effective Date',
						// margin : '5 0 0 0',
						maxWidth : 260,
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
						maxWidth : 260,
						// margin : '5 0 0 0',
						bind : {
							store : '{stateList}'
						},
						listConfig : {
							minWidth : 200
						},
						name : 'state'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Case Identifier',
						// margin : '5 0 0 0',
						maxWidth : 300,
						reference : 'spousalSupportCaseIdentifier',
						name : 'caseIdentifier'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Doc Tracking Id',
						// margin : '5 0 0 0',
						maxWidth : 300,
						name : 'docId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Pay Cycle',
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						forceSelection : true,
						allowBlank : false,
						maxWidth : 260,
						// margin : '5 0 0 0',
						bind : {
							store : '{garnishmentPayCycleList}'
						},
						value : 'W',
						name : 'payCycle'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'CCPA Max %',
						// margin : '5 0 0 0',
						decimalPrecision : 4,
						maxWidth : 260,
						allowBlank : false,
						name : 'ccpaMax'
					}, {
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
								name : 'excludeS125',
								inputValue : 1,
								uncheckedValue : 0
							}, {
								boxLabel : '401K',
								margin : '0 0 0 10',
								name : 'isExclude401K',
								inputValue : 1,
								uncheckedValue : 0
							} ]
						} ]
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
						items : [ {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'spousalVendorId',
							name : 'vendorId'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 150,
							// margin : '0 0 0 10',
							maxWidth : 240,
							reference : 'spousalVendorNumber',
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
						} ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update User',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'userId'
					} ]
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
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						margin : '0 0 0 10',
						maxWidth : 300,
						value : '$0',
						reference : 'spousalSupportOutstandingCredit',
						name : 'outstandingCredit'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Inactive Reason',
						valueField : 'inactive',
						displayField : 'inactiveDescription',
						queryMode : 'local',
						maxWidth : 300,
						margin : '0 0 0 10',
						bind : {
							store : '{garnishmentInactiveReasonList}',
							disabled : '{rfSpousalSupportActive.checked}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'spousalSupportInActiveReason',
						name : 'inactiveReason'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Expiry Date',
						format : Helper.getDefaultDateFormat(),
						margin : '5 0 0 10',
						maxWidth : 240,
						name : 'expiryDate'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Order Identifier',
						margin : '6 0 0 10',
						maxWidth : 300,
						reference : 'spousalSupportOrderIdentifier',
						name : 'orderIdentifier'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Period Amount',
						margin : '7 0 0 10',
						maxWidth : 240,
						allowBlank : false,
						name : 'payPeriodAmount'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden',
						margin : '0 0 0 10'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						maxWidth : 300,
						margin : '10 0 0 10',
						reference : 'spousalVendorName',
						name : 'vendorName'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						maxWidth : 300,
						margin : '0 0 0 10',
						name : 'updateDatetime'
					} ]
				} ]
			} ]
		},*/
		// Fieldset in Spousal Support - end
		//]},
		{
			xtype : 'grid',
			reference : 'eorEmployeeGarnishmentNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 0 0 0',
			width : '100%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'Comment',
				dataIndex : 'note',
				flex : 1,
				minWidth : 350
			}, {
				text : 'By',
				dataIndex : 'userId',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				// flex : 1,
				minWidth : 120
			} ],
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
			items : [ {
				xtype : 'tbspacer',
				width : 450
			}, {
				xtype : 'button',
				text : 'Add / Update',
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
			} ]
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Note Id',
			name : 'textId',
			width : '80%'
		},{
			xtype : 'hiddenfield',
			fieldLabel : 'Update Count',
			name : 'updateCount',
			width : '80%'
		},{
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			labelAlign : 'top',
			// margin : '5 0 0 0',
			allowBlank : false,
			width : '70%',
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
				name : 'userId'
			}, {
				xtype : 'tbspacer',
				width : 90
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Update Date',
				name : 'updateDatetime'
			} ]
		}]} ]
	}

	]

});