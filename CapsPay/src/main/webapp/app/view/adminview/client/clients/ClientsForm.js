/**
 * Client - clients form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clients.ClientsForm',
{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'client-clientsform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 140
	},
	items : [

			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'Client Id',
				hidden : true,
				name : 'clientId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* eof the hidden field */
			{
				xtype : 'container',
				layout : 'column',
				items : [
						{
							columnWidth : .45,
							maxWidth : 520,
							xtype : 'container',
							layout : {
								type : 'vbox',
								pack : 'start',
								align : 'stretch'
							},
							defaults : {
								labelWidth : 140,
								width : '100%'
							},
							items : [
									{
										xtype : 'customtextfield',
										fieldLabel : 'Client Name',
										maxWidth : 470,
										maxLength : 100,
										allowBlank : false,
										reference : 'txtClientName',
										name : 'clientName', 
										 listeners : { 
											 blur : 'onClientNameEnter'
										}
									},
									{
										xtype : 'fieldcontainer',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											width : '50%',
											labelWidth : 140
										},
										items : [
												{
													xtype : 'customtextfield',
													fieldLabel : 'Client Number',
													name : 'amCustomerNum',
													allowBlank : false,
													maxLength : 8,
													maxWidth : 220
												},
												{
													xtype : 'customtextfield',
													fieldLabel : 'FEIN Number',
													margin : '0 0 0 10',
													labelWidth : 100,
													flex : 1,
													reference : 'txtFeinNumber',
													minLength :9,
													maxLength : 10,
													maskType: 'fein',
													maskRe: /[+0-9]/,
													// maxWidth:250,
													name : 'feinNumber'
												}

										]
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Client Type',
										valueField : 'lookupId',
										displayField : 'value',
										allowBlank : false,
										queryMode : 'local',
										bind : {
											store : '{clientTypeComboList}'
										},
										name : 'clientTypeId',
										reference : 'clientTypeCmb',
										maxWidth : 300, 
										 listeners : { 
											 change : 'onClienTypeSelect'
										}
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Tracking Key Set',
										name : 'trackingKeySetId',
										valueField : 'trackingKeySetId',
										displayField : 'setName',
										queryMode : 'local',
										reference : 'trackingKeySetCombo',
										bind : {
											store : '{trackingKeySetComboList}'
										},
										maxWidth : 300
									},
									{
										xtype : 'container',
										width : '100%',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											labelWidth : 140,
											width : '50%'
										},
										items : [
												{
													xtype : 'combo',
													selectOnFocus : true,
													fieldLabel : 'Default Department',
													//name : 'defaultDepartment',
													valueField : 'lookupId',
													displayField : 'value',
													//maxWidth : 300,
													maxWidth : 220,
													name : 'departmentId',
													queryMode : 'local',
													bind : {
														store : '{defaultDepartmentComboList}'
													},
													reference : 'departmentCmb'
												},
												{
													xtype : 'textfield',
													fieldLabel : 'User Id Prefix',
													margin : '0 0 0 10',
													labelWidth : 100,
													maxLength : 9,
												    flex:1,
												    reference : 'txtUserIdPrefix',
													//maxWidth : 220,
													name : 'userIdPrefix'
												}

										]
									},
									{
										xtype : 'container',
										width : '100%',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											inputValue : 1,
											uncheckedValue : 0
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'Waive Mp',
													name : 'waiveMp',
													reference : 'cbWaiveMp',
													labelWidth : 140,
													width : 177
												},
												{
													xtype : 'textfield',
													style : 'visibility : hidden',
													submitValue : false,
													flex : 1
												},
												{
													xtype : 'checkbox',
													labelWidth : 160,
													width : 180,
													labelAlign : 'right',
													fieldLabel : 'Use CostCode Mapping',
													name : 'useCostcodeMapping'
												}

										]
									},
									{
										xtype : 'container',
										width : '100%',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											labelWidth : 140
										},
										items : [
												{
													xtype : 'customtextfield',
													fieldLabel : 'Home Venue',
													flex : 1,
													maxWidth : 300,
													// width :
													// '50%',
													// maxWidth:350,
													maxLength : 10,
													name : 'homeVenue'
												}
												/*,
												{
													xtype : 'checkbox',
													fieldLabel : 'Incl Gold Hrs In Week Gty',
													name : 'inclGoldHrsInWeeklyGty',
													margin : '0 0 0 10',
													width : 180,
													labelAlign : 'right',
													// flex:1,
													labelWidth : 160,
													inputValue : 1,
													uncheckedValue : 0
												// ,
												// width : '50%'
												}*/

										]
									},
									{
										xtype : 'container',
										width : '100%',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											pack : 'start',
											align : 'stretch'
										},
										defaults : {
											// labelWidth : 140,
											inputValue : 1,
											uncheckedValue : 0
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'Active',
													labelWidth : 140,
													width : 177,
													reference : 'rfActive',
													// maxWidth:200,
													// width :
													// '35%',
													name : 'isActive'

												},
												{
													xtype : 'textfield',
													style : 'visibility : hidden',
													submitValue : false,
													flex : 1
												},
												{
													xtype : 'checkbox',
													// width :
													// '65%',
													labelWidth : 240,
													width : 260,
													labelAlign : 'right',
													// flex:1,
													fieldLabel : 'Unlock Commercial Job-title Pay-Rates',
													checked : true,
													name : 'unlockCommercialOccPayRates'// ,
												// margin : '0 0
												// 0 20'
												}

										]
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Report Group',
										name : 'reportGroupId',
										allowBlank : false,
										valueField : 'reportGroupId',
										displayField : 'reportGroupCode',
										queryMode : 'local',
										listConfig : {
											minWidth : 400
										},
										bind : {
											store : '{reportGroupComboList}'
										},
										maxWidth : 300
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Disk Format',
										name : 'diskFormatId',
										valueField : 'diskFormatId',
										displayField : 'diskFormat',
										queryMode : 'local',
										bind : {
											store : '{diskFormatComboList}'
										},
										maxWidth : 300
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Cost Group',
										name : 'costGroupId',
										valueField : 'costGroupId',
										displayField : 'costGroup',
										queryMode : 'local',
										bind : {
											store : '{costGroupComboList}'
										},
										maxWidth : 300
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Start Of 1st WorkPeriod (blank or start of 2013)',
										name : 'startOfWorkPeriod',
										reference : 'startOfWorkPeriodField',
										format : Helper.getDefaultDateFormat(),
										minValue : '2013-12-25',
										maxValue : '2014-01-08',
										maxWidth : 250
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Client Parent',
										name : 'clientParentId',
										valueField : 'clientId',
										displayField : 'clientName',
										reference : 'clientParentCombo',
										queryMode : 'local',
										listConfig : {
											minWidth : 400
										},
										bind : {
											store : '{clientParentComboList}'
										},
										maxWidth : 400,
										listeners : {
//											select : 'onClientSelect',
											specialkey : 'onClientEnter'
										}
									},
									{
										xtype : 'container',
										width : '100%',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											align : 'stretch'
										},
										defaults : {
											labelWidth : 140,
											width : '50%',
											inputValue : 1,
											uncheckedValue : 0
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'Auto Timecard Refresh',
													// maxWidth
													// :
													name : 'isAutoTimecardRefresh'
												},
												{
													xtype : 'textfield',
													style : 'visibility : hidden',
													submitValue : false,
													flex : 1
												}
												/*,
												{
													xtype : 'checkbox',
													fieldLabel : 'Use Show/Maint',
													disabled : true,
													reference : 'cbIsUseShowMaint',
													name : 'isUseShowMaint',
													margin : '0 0 0 20'
												}*/

										]
									},
									{
										xtype : 'container',
										width : '100%',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											labelWidth : 140,
											width : '50%'
										},
										items : [
												{
													xtype : 'customtextfield',
													fieldLabel : 'External Client Id',
													maxLength : 40,
													reference : 'externalClientIdField',
													name : 'externalClientId'
												},
												{
													xtype : 'numberfield',
													fieldLabel : 'External Client Id Len',
													name : 'externalClientIdLen',
													reference : 'externalClientIdLenField',
													allowDecimals : false,
													maxValue : 99,
												    minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false,
													flex : 1,
													maxLength : 40,
													//maxWidth : 220,
													margin : '0 0 0 20'
												}

										]
									},
									{
										xtype : 'container',
										width : '100%',
										maxWidth : 470,
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											width : '50%'
										},
										items : [
												{
													xtype : 'displayfield',
													fieldLabel : 'Last updated By',
													labelWidth : 140,
													name : 'updateUserId'
												},
												{
													xtype : 'displayfield',
													fieldLabel : '@',
													labelWidth : 20,
													name : 'updateDatetime',
													margin : '0 0 0 20'
												}
										]
									}
							]
						},
						{
							columnWidth : .55,
							xtype : 'container',
							maxWidth : 750,
							margin : '0 0 0 10',
							layout : {
								type : 'vbox',
								align : 'stretch',
								pack : 'start'
							},
							defaults : {
								labelWidth : 160,
								width : '100%'
							},
							items : [
									{
										xtype : 'textfield',
										fieldLabel : 'Client Email',
										maxLength : 150,
										vtype : 'email',
										name : 'clientCoordinatorEmail',
										reference : 'clientCoordinatorField',
										maxWidth : 500
									},
									{
										xtype : 'fieldcontainer',
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											labelWidth : 160,
											width : '50%',
											inputValue : 1,
											uncheckedValue : 0
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'Allow External Use',
													name : 'allowClientUse',
													reference : 'allowClientUseCheckBox',
													bind : {
														disabled : '{!rfActive.checked}'
													},
													listeners : {
														change : 'onAllowExternalUseChange'
													},
													maxWidth : 200
												},
												{
													xtype : 'checkbox',
													fieldLabel : 'Hide Gross From Project User',
													name : 'hideGrossFromProjectUser',
													margin : '0 0 0 15',
													labelWidth : 170,
													maxWidth : 200
												},
												{
													xtype : 'checkbox',
													fieldLabel : 'is Egnyte',
													name : 'isEgnyte',
													margin : '0 0 0 10',
													labelWidth : 55,
													maxWidth : 80
												},
												{
													xtype : 'checkbox',
													fieldLabel : 'has Outstanding Balance',
													name : 'hasOutstandingBalance',
													margin : '0 0 0 5',
													labelWidth : 60,
													maxWidth : 220,
													hidden : true
												}
										]
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Default Project Special Rule',
										name : 'projectSpecialRuleId',
										valueField : 'lookupId',
										displayField : 'value',
										queryMode : 'local',
										listConfig : {
											minWidth : 500
										},
										bind : {
											store : '{projectSpecialRuleComboList}'
										},
										maxWidth : 500,
										reference : 'projectSpecialRuleCmb'
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Time Card SOW',
										allowBlank : false,
										name : 'timeCardSow',
										valueField : 'timeCardSow',
										displayField : 'timecardSOWDescription',
										queryMode : 'local',
										value : 'ANY',
										listConfig : {
											minWidth : 500
										},
										bind : {
											store : '{timecardSOWComboList}'
										},
										maxWidth : 500
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Producers Week SOW',
										name : 'producersWeekSow',
										valueField : 'producersWeekSow',
										displayField : 'producersWeekSOWDesc',
										reference : 'cmbProducersWeekSow',
										queryMode : 'local',
										value : 'ANY',
										listConfig : {
											minWidth : 500
										},
										bind : {
											store : '{producersWeekSOWComboList}'
										},
										maxWidth : 500, 
										listeners : { 
											 change : 'onProducersWeekSow'
										}
									},
									{
										xtype : 'fieldcontainer',
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											labelWidth : 160,
											width : '50%'
										},
										items : [
												{
													xtype : 'datefield',
													fieldLabel : 'Default Producers Wk',
													name : 'startOfProducersWeek',
													reference : 'dfStartOfProducersWeek',
//													disabledDays :  [0, 6],
													format : Helper.getDefaultDateFormat(),
													maxWidth : 300
												},
												{
													xtype : 'combo',
													selectOnFocus : true,
													allowBlank : false,
													fieldLabel : 'Premium OT',
													name : 'ignorePremiumOt',
													valueField : 'premiumOT',
													displayField : 'premiumOTDesc',
													queryMode : 'local',
													margin : '0 0 0 20',
													bind : {
														store : '{premiumOTComboList}'
													},
													listConfig : {
														minWidth : 300
													},
													flex : 1,
													value : 2,
													labelWidth : 80,
													maxWidth : 300
												}

										]
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Billing Pool',
										name : 'clientBillingPoolId',
										valueField : 'clientBillingPoolId',
										displayField : 'poolName',
										queryMode : 'local',									
										bind : {
											store : '{clientBillingPoolComboList}'
										},
										maxWidth : 500
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Product Line',
										name : 'productLineId',
										allowBlank : false,
										valueField : 'productLineId',
										displayField : 'productLine',
										queryMode : 'local',
										bind : {
											store : '{productLineComboList}'
										},
										maxWidth : 500
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Wc Group',
										name : 'wcGroupId',
										valueField : 'wcGroupId',
										displayField : 'wcGroup',
										queryMode : 'local',
										listConfig : {
											minWidth : 500
										},
										bind : {
											store : '{wcGroupComboList}'
										},
										maxWidth : 500
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Check Stub Detail',
										name : 'checkStubDetail',
										valueField : 'checkStubId',
										displayField : 'checkStubType',
										queryMode : 'local',
										bind : {
											store : '{checkSubDetailComboList}'
										},
										maxWidth : 500
									},
									{
										xtype : 'fieldcontainer',
										layout : {
											type : 'hbox',
											align : 'stretch',
											pack : 'start'
										},
										defaults : {
											labelWidth : 160,
											width : '33%'
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'Force SUI on Res',
													name : 'isForceSuiOnRes',
													inputValue : 1,
													uncheckedValue : 0,
													maxWidth : 190
												},
												{
													xtype : 'checkbox',
													fieldLabel : 'Force WC on Res',
													name : 'isForceWcOnRes',
													inputValue : 1,
													uncheckedValue : 0,
													margin : '0 0 0 10',
													labelWidth : 115,
													maxWidth : 140
												},
												{
													xtype : 'combo',
													selectOnFocus : true,
													fieldLabel : 'Credit Terms',
													allowBlank : false,
													name : 'creditTerms',
													valueField : 'value',
													displayField : 'description',
													queryMode : 'local',
													margin : '0 0 0 5',
													listConfig : {
														minWidth : 500
													},
													bind : {
														store : '{creditTermsComboList}'
													},
													width : '40%',
													labelWidth : 120,
													maxWidth : 320
												}
										]
									},
									{
										xtype : 'container',
										layout : 'hbox',
										defaults : {
											labelWidth : 160,
											width : '33%'
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'No Billing Cutoffs',
													name : 'isNoBillingCutoffs',
													inputValue : 1,
													uncheckedValue : 0,
													maxWidth : 190
												},
												{
													xtype : 'checkbox',
													fieldLabel : "Don't Bill FUTA CR",
													name : 'isNoBillFutaCr',
													inputValue : 1,
													uncheckedValue : 0,
													margin : '0 0 0 10',
													labelWidth : 115,
													maxWidth : 140
												},
												{
													xtype : 'customnumberfield',
													fieldLabel : 'Credit Limit',
													name : 'creditLimit',
													margin : '0 0 0 5',
													decimalPrecision : 2,
													maxValue : 9999999,
													margin : '0 0 0 5',
													width : '40%',
													labelWidth : 120,
													maxWidth : 320
												}
										]
									},
									{
										xtype : 'container',
										layout : 'hbox',
										defaults : {
											labelWidth : 160,
											inputValue : 1,
											uncheckedValue : 0,
											width : '33%'
										},
										items : [
												{
													xtype : 'checkbox',
													fieldLabel : 'Allow Employee Punches',
													name : 'isAllowEmployeePunch',
													//width : '30%',
													maxWidth : 190
												},
												{
													xtype : 'checkbox',
													fieldLabel : "Force No Fringe Calc",
													name : 'isForceNoFringeCalc',
													margin : '0 0 0 10',
													labelWidth : 115,
													maxWidth : 140
												},
												{
													xtype : 'checkbox',
													fieldLabel : "Wage Base Per Client",
													name : 'wageBasePerClient',
													margin : '0 0 0 5',
													labelWidth : 120,
													maxWidth : 320
												}
										/*,
										{
											xtype : 'checkbox',
											fieldLabel : "Sick Time Accrual",
											name : 'isSickTimeAccrual',
											inputValue : 1,
											uncheckedValue : 0,
											margin:'0 0 0 5',
											labelWidth : 115,
											labelStyle:'padding-right:0px;',
											maxWidth : 140
										}*/

										]
									},
									{
										xtype : 'checkbox',
										fieldLabel : "Sick Time Accrual",
										reference : 'sickTimeAccrualField',
										name : 'isSickTimeAccrual',
										checked : true,
										inputValue : 1,
										uncheckedValue : 0,
										labelWidth : 160,
										maxWidth : 200
									},
									{
										xtype : 'displayfield',
										fieldLabel : 'Created On',
										labelWidth : 70,
										name : 'createDate',
										margin : '25 0 0 0',
										reference : 'createDateFld'
									}

							]
						} ]
			} ]
});