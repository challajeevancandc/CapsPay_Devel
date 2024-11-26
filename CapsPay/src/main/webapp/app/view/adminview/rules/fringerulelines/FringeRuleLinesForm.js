/**
 * Admin's rules - Fringe Rule Lines form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-fringerulelinesform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	isDuplicateBtn : true,
	isShiftsWindow : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	fieldDefaults : {
		anchor : '100%',
		labelAlign : 'top',
		labelSeparator : ''
	},
	items : [{
		xtype : 'form',
		reference : 'fringleLineEffectiveForm',
		border : false,
		autoHeight : true,
		items : [
		/* 1st row */
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				width : '25%',
				maxWidth : 120,
				format : Helper.getDefaultDateFormat(),
				reference : 'effectiveDate',
				allowBlank : false,
				name : 'effectiveDate'
			}, {
				xtype : 'datefield',
				fieldLabel : 'Expiry Date',
				width : '25%',
				maxWidth : 120,
				format : Helper.getDefaultDateFormat(),
				margin : '0 0 0 10',
				reference : 'expiryDate',
				name : 'expiryDate'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				width : '25%',
				maxWidth : 260,
				labelStyle : 'visibility:hidden'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Effective-Dated rows',
				width : '25%',
				maxWidth : 130,
				margin : '0 0 0 10',
				valueField : 'effectiveDate',
				displayField : 'effectiveDate',
				reference : 'effectiveDateList',
				queryMode : 'local',
				bind : {
					store : '{fringeLineEfectiveDateComboList}'
				},
				submitValue : false,
				name : 'effectiveDate',
				listeners : {
					select : 'onEffectiveDateSelect'
				}
			}]
		}]
	}, {
		xtype : 'form',
		reference : 'fringleRuleLineInfoForm',
		border : false,
		autoHeight : true,
		items : [
		/* 2nd row */
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				labelSeparator : ''
			},
			items : [ /* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'id FringeRuleLine',
				hidden : true,
				name : 'fringeLineId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount',
				anchor : '70%'
			},
			/* eof the hidden field */
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Fringe Type & Sub-Type',
				width : '35%',
				maxWidth : 250,
				valueField : 'fringeTypeId',
				displayField : 'fringeTypes',
				queryMode : 'local',
				forceSelection : true,
				allowBlank : false,
				listConfig : {
					minWidth : 350
				},
				bind : {
					store : '{fringeTypeList}'
				},
				listeners: {
					change: 'onFringeTypeChange'
				},
				reference : 'fringeTypeCombo',
				name : 'fringeTypeId'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Pay To Employee',
				inputValue : 1,
				uncheckedValue : 0,
				width : '30%',
				maxWidth : 120,
				margin : '0 0 0 10',
				reference : 'payToEmployeeCheckBox',
				name : 'payToEmployee'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Bill To Client',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 120,
				reference : 'billToClientCheckBox',
				name : 'billToClient',
				listeners : {
					change : 'onBillToClientSelected'
				}
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Pay Type Code',
				width : '25%',
				maxWidth : 130,
				margin : '0 0 0 10',
				reference : 'payTypeCodeField',
				name : 'payTypeCode'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'HNW Do Not Calculate',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 130,
				reference : 'hnwDoNotCalculate',
				name : 'isHNWDoNotCalculate'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Info Only',
				inputValue : 1,
				uncheckedValue : 0,
				width : '30%',
				maxWidth : 120,
				margin : '0 0 0 10',
				reference : 'infoOnlyCheckBox',
				name : 'isInfoOnly',
				listeners : {
					change : 'onInfoOnlySelected'
				}
			}]
		},
		/* 3rd row */
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				width : '35%',
				maxWidth : 250,
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Include Payments for:',
					width : '65%',
					maxWidth : 120
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Holiday Fringes',
					labelWidth : '120',
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					width : '40%',
					maxWidth : 130,
					reference : 'includeHolidayCheckBox',
					name : 'includeHoliday'
				}]
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Vacation Fringes',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 120,
				reference : 'includeVacationCheckBox',
				name : 'includeVacation'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Gross',
				inputValue : 1,
				uncheckedValue : 0,
				width : '30%',
				maxWidth : 120,
				margin : '0 0 0 10',
				reference : 'includeGrossCheckBox',
				name : 'includeGross'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Night Premium Gross',
				inputValue : 1,
				uncheckedValue : 0,
				width : '30%',
				maxWidth : 120,
				margin : '0 0 0 10',
				reference : 'includeNpCheckBox',
				name : 'includeNp'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Pension Gross',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 20',
				reference : 'includePGCheckBox',
				name : 'isIncludePensionGross',
				listeners : {
					change : 'isIncludePensionGrossChange'
				}
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Pension Units',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				reference : 'includePUCheckBox',
				name : 'isIncludePensionUnits',
				listeners : {
					change : 'isIncludePensionUnitsChange'
				}
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Training Trust',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				reference : 'trainingTrustChk',
				name : 'isTrainingTrust'
			}]
		}]
	}, {
		xtype : 'form',
		reference : 'fringeLineRuleDetailForm',
		border : false,
		autoHeight : true,
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'fringeLineDetailId',
			hidden : true,
			name : 'fringeLineDetailId',
			anchor : '70%'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'vendorId',
			hidden : true,
			name : 'vendorId',
			reference : 'txtVendorId'
		},
		/* 4th row */
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			height : 60,
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'customnumberfield',
				fieldLabel : 'Amount(e.g. enter 3.719% as 0.03719)',
				width : '30%',
				labelWidth : 250,
				maxWidth : 250,
				maxValue : 99999.999999,
				decimalPrecision : 6,
				cls : 'fringeamount',
				reference : 'fringeAmountField',
				name : 'amount'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Multiplier Code',
				width : '35%',
				maxWidth : 200,
				margin : '0 0 0 10',
				valueField : 'multiplierCode',
				displayField : 'multiplierCodeDesc',
				queryMode : 'local',
				forceSelection : true,
				allowBlank : false,
				listConfig : {
					minWidth : 450
				},
				bind : {
					store : '{multiplierCodeList}'
				},
				listeners: {
					change: 'onMultiplierCodeChange'
				},
				reference : 'multiplierCodeCombo',
				name : 'multiplierCode'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Time Rounding Code',
				width : '25%',
				maxWidth : 130,
				margin : '0 0 0 10',
				valueField : 'roundingCode',
				displayField : 'roundingCodeDesc',
				queryMode : 'local',
				forceSelection : true,
				allowBlank : false,
				bind : {
					store : '{roundingCodeList}'
				},
				name : 'roundingCode'
			},
			{
				xtype : 'customnumberfield',
				fieldLabel : 'ER Match Max Percent (e.g. enter 3.719% as 0.03719)',
				width : '30%',
				maxWidth : 287,
				margin : '0 0 0 10',
				cls : 'fringeamount',
				maxValue : 99999.999999,
				decimalPrecision : 6,
				name : 'erMatchMaxPercent',
				reference : 'erMatchMaxPercentField',
				flex : 1
			},
				{
					xtype: 'checkbox',
					fieldLabel: 'Show ER Match on Check Stub',
					labelWidth: 250,
					width: '25%',
					Height: 60,
					maxWidth : 200,
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					reference : 'showOnCheckStub',
					name : 'isShowOnCheckStub'
				}
				]
		},
			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					labelSeparator : ''
				},
				items: [{
					xtype: 'fieldcontainer',
					layout: 'vbox',
					width: '70%',
					items: [{
						xtype : 'fieldcontainer',
						layout : 'hbox',
						defaults : {
							labelWidth : 120,
						},
						items : [{
							xtype : 'customnumberfield',
							fieldLabel : 'Min Units per TC',
							width : '30%',
							maxWidth : 120,
							decimalPrecision : 4,
							name : 'minimumUnits'
						}, {
							xtype : 'customnumberfield',
							fieldLabel : 'Max Units per TC',
							width : '30%',
							maxWidth : 120,
							decimalPrecision : 4,
							margin : '0 0 0 10',
							name : 'maximumUnits'
						}, {
							xtype : 'customnumberfield',
							fieldLabel : 'Max Units per Day',
							width : '30%',
							maxWidth : 120,
							decimalPrecision : 4,
							margin : '0 0 0 10',
							name : 'maximumUnitsDaily'
						}, {
							xtype : 'customnumberfield',
							fieldLabel : 'Max Units Per Week',
							width : '30%',
							maxWidth : 120,
							decimalPrecision : 4,
							margin : '0 0 0 10',
							name : 'maxUnitsPerWeek'
						}, {
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Number',
							width : '30%',
							maxWidth : 120,
							margin : '0 0 0 10',
							reference : 'txtVendorNumber',
							name : 'vendorNumber',
							listeners : {
								change : 'onVendorNumberChange',
								specialkey : 'onVendorNumberEnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							cls : 'searchButton',
							tooltip : 'Find Vendor',
							margin : '26 10 0 10',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}, {
							xtype : 'displayfield',
							fieldLabel : 'Vendor Name',
							margin : '0 0 0 10',
							reference : 'txtVendorName',
							name : 'vendorName'
						}

						]
					},
						/* 6th row */
						{
							xtype : 'fieldcontainer',
							layout : 'hbox',
							defaults : {
								labelSeparator : ''
							},
							items : [{
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Daily',
								width : '20%',
								maxWidth : 120,
								name : 'capDaily'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Episode',
								width : '20%',
								maxWidth : 120,
								margin : '0 0 0 10',
								name : 'capEpisode'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Project',
								width : '20%',
								maxWidth : 120,
								margin : '0 0 0 10',
								name : 'capProject'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Annual',
								width : '20%',
								maxWidth : 120,
								margin : '0 0 0 10',
								name : 'capAnnual'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Cap Annual per Client',
								width : '20%',
								maxWidth : 130,
								margin : '0 0 0 10',
								name : 'capAnnualPerClient'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Min Amt Daily',
								width : '20%',
								maxWidth : 120,
								margin : '0 0 0 10',
								name : 'minAmtDaily'
							},{
								xtype : 'checkbox',
								fieldLabel: 'Shift',
								inputValue : 1,
								uncheckedValue : 0,
								margin : '0 0 0 10',
								width : '20%',
								reference: 'shiftCheckBox',
								name: 'isShift',
								handler: 'onShiftCheckBoxChange'

							}]
						}]

				},{
					xtype: 'fieldcontainer',
					layout: 'vbox',
					width: '30%',
					border: true,
					items: [{
						xtype: 'fieldcontainer',
						layout: 'vbox',

						items: [{
							xtype: 'fieldcontainer',
							layout: 'hbox',
							defaults: {
								labelSeparator: ''
							},
						}]
					},{
						xtype: 'grid',
						reference: 'shiftGrid',
						hidden: true,
						//width: '30%',
						columnLines: true,
						border: true,
						columns: [{
							text: 'Total partial shifts in a week',
							dataIndex: 'totalPartialShifts',
							width: 200
						}, {
							text: 'Total fringe',
							dataIndex: 'totalFringe',
							width: 200
						},],
						bind: {
							store: {
								data: [
									{ totalPartialShifts: '1', totalFringe: '1' },
									{ totalPartialShifts: '2', totalFringe: '2' },
									{ totalPartialShifts: '3', totalFringe: '3' },
									{ totalPartialShifts: '4', totalFringe: '4' },
									{ totalPartialShifts: '5', totalFringe: '5' },
									{ totalPartialShifts: '6', totalFringe: '6' },
									{ totalPartialShifts: '7', totalFringe: '7' },
								]
							}
						}
					}]
				}]
			}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			width : '20%',
			maxWidth : 120,
			cls : 'fringelineruleCls',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'userId',
			cls : 'fringelineruleCls'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			cls : 'fringelineruleCls',
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			cls : 'fringelineruleCls',
			name : 'updateDatetime'
		}]
	}]
});