/**
 * Client - clients form view
 * 
 * @author kshahu
 */

Ext
		.define(
				'CapsPay.view.adminview.client.clients.ClientsForm',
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
						labelWidth : 140,
					},
					items : [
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
											items : [{
												xtype : 'customtextfield',
												fieldLabel : 'Id Client',
												//anchor : '40%',
												hidden : true,
												name : 'clientId'
											},
													{
														xtype : 'customtextfield',
														fieldLabel : 'Client Name',
														maxWidth : 470,
														maxLength : 100,
														allowBlank : false,
														name : 'clientName'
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
																	name : 'clientNumber',
																	allowBlank : false,
																	maxLength : 8,
																	maxWidth : 220
																},
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'FIEN Number',
																	margin : '0 0 0 10',
																	labelWidth : 100,
																	flex : 1,
																	// maxWidth:250,
																	name : 'fienNumber'
																}

														]
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Client Type',
														name : 'clientType',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
//														listConfig : {
//															minWidth : 400
//														},
//														bind : {
//															store : '{clietTypeList}'
//														},
														maxWidth : 300
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Tracking Key Set',
														name : 'trackingKeySetId',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
//														listConfig : {
//															minWidth : 400
//														},
//														bind : {
//															store : '{trackingKeySetList}'
//														},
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
																	name : 'defaultDepartment',
																	valueField : 'id',
																	displayField : 'value',
																	//maxWidth : 300,
																	maxWidth : 220,
																	listConfig : {
																		minWidth : 400
																	},
																	queryMode : 'local'//,
																	/*bind : {
																		store : '{defaultDepartmentList}'
																	}*/
																},
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'User Id Prefix',
																	margin : '0 0 0 10',
																	labelWidth : 100,
																	maxLength : 9,
																    flex:1,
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
																	labelWidth : 140,
																	width : 177
																},
																{
																	xtype : 'textfield',
																	style : 'visibility : hidden',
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
																	// width :
																	// '50%',
																	// maxWidth:350,
																	maxLength : 10,
																	name : 'homeVenue'
																},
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
																}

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
//														allowBlank : false,
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 400
														},
														bind : {
															store : '{reportGroupList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Disk Format',
														name : 'diskFormatId',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 400
														},
														bind : {
															store : '{diskFormatList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Cost Group',
														name : 'costGroupId',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 400
														},
														bind : {
															store : '{costGroupList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'datefield',
														fieldLabel : 'Start Of 1st WorkPeriod (blank or start of 2013)',
														name : 'startOfWorkPeriod',
														format : Helper.getDefaultDateFormat(),
														maxWidth : 250
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Client Parent',
														name : 'clientParentId',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 400
														},
														bind : {
															store : '{clientParentList}'
														},
														maxWidth : 400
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
																	flex : 1
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Use Show/Maint',
																	name : 'isUseShowMaint',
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
															labelWidth : 140,
															width : '50%'
														},
														items : [
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'External Client Id',
																	maxLength : 40,
																	name : 'externalClientId'
																},
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'External Client Id Len',
																	name : 'externalClientIdLen',
																	flex : 1,
																	maxLength : 40,
																	//maxWidth : 220,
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
												labelWidth : 170,
												width : '100%'
											},
											items : [
													{
														xtype : 'customtextfield',
														fieldLabel : 'Client Email',
														maxLength : 50,
														vtype : 'email',
														name : 'clientCoordinatorEmail',
														maxWidth : 500

													},
													/*
													 * { xtype :
													 * 'container', layout : {
													 * type:'hbox',
													 * align:'stretch',
													 * pack:'start' }, defaults : {
													 * labelWidth : 170, width :
													 * '40%' }, items : [ {
													 * xtype : 'combo',
													 * fieldLabel : 'Caps
													 * Coordinators', name :
													 * 'capsCoordinator',
													 * valueField : 'id',
													 * displayField : 'value',
													 * queryMode : 'local',
													 * maxWidth:400, width :
													 * '60%', listConfig:{
													 * minWidth:500 }, bind : {
													 * store :
													 * '{capsCoordinatorList}' } }, {
													 * xtype : 'combo', name :
													 * 'capsCoordinator2',
													 * valueField : 'id',
													 * displayField : 'value',
													 * queryMode : 'local',
													 * maxWidth:200,
													 * listConfig:{ minWidth:500 },
													 * bind : { store :
													 * '{capsCoordinatorList}' },
													 * margin : '0 0 0 20' }
													 *  ] },
													 */
													{
														xtype : 'fieldcontainer',
														layout : {
															type : 'hbox',
															align : 'stretch',
															pack : 'start'
														},
														defaults : {
															labelWidth : 170,
															width : '50%',
															inputValue : 1,
															uncheckedValue : 0
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Allow External Use',
																	name : 'allowClientUse',
																	bind : {
																		disabled : '{!rfActive.checked}'
																	},
																	maxWidth : 180
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Hide Gross From Project User',
																	name : 'hideGrossFromProjectUser',
																	margin : '0 0 0 15',
																	labelWidth : 185,
																	maxWidth : 220
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'is Egnyte',
																	name : 'isEgnyte',
																	margin : '0 0 0 5',
																	labelWidth : 60,
																	maxWidth : 220
																}

														]
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Default Project Special Rule',
														name : 'projectSpecialRule',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 500
														},
														bind : {
															store : '{defaultProjectSpecialRuleList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Time Card SOW',
														name : 'timeCardSow',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
//														listConfig : {
//															minWidth : 500
//														},
//														bind : {
//															store : '{timecardSOWList}'
//														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Producers Week SOW',
														name : 'producersWeekSow',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 500
														},
														bind : {
															store : '{producersWeekSOWList}'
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
															labelWidth : 170,
															width : '50%'
														},
														items : [
																{
																	xtype : 'datefield',
																	fieldLabel : 'Default Producers Wk',
																	name : 'defaultProducersWk',
																	value : new Date(),
																	format : Helper
																			.getDefaultDateFormat(),
																	maxWidth : 300
																},
																{
																	xtype : 'combo',
																	selectOnFocus : true,
																	fieldLabel : 'Premium OT',
																	name : 'ignorePremiumOt',
																	valueField : 'id',
																	displayField : 'value',
																	queryMode : 'local',
																	margin : '0 0 0 20',
																	bind : {
																		store : '{premiumOTList}'
																	},
																	flex : 1,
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
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 500
														},
														bind : {
															store : '{billingPoolList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Product Line',
														name : 'productLineId',
//														allowBlank : false,
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 500
														},
														bind : {
															store : '{productLineList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Wc Group',
														name : 'wcGroupId',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 500
														},
														bind : {
															store : '{wcGroupList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Check Stub Detail',
														name : 'checkStubDetail',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig : {
															minWidth : 500
														},
														bind : {
															store : '{checkSubDetailList}'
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
															labelWidth : 170,
															width : '33%'
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Force SUI on Res',
																	name : 'isForceSUIOnRes',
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
																	labelWidth : 130,
																	maxWidth : 150
																},
																{
																	xtype : 'combo',
																	selectOnFocus : true,
																	fieldLabel : 'Credit Terms',
//																	allowBlank : false,
																	name : 'creditTerms',
																	valueField : 'id',
																	displayField : 'value',
																	queryMode : 'local',
																	margin : '0 0 0 5',
																	listConfig : {
																		minWidth : 500
																	},
																	bind : {
																		store : '{creditTermsList}'
																	},
																	width : '40%',
																	labelWidth : 135,
																	maxWidth : 320
																}

														]
													},
													{
														xtype : 'container',
														layout : 'hbox',
														defaults : {
															labelWidth : 170,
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
																	labelWidth : 130,
																	maxWidth : 150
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
																	labelWidth : 135,
																	maxWidth : 320
																}

														]
													},
													{
														xtype : 'container',
														layout : 'hbox',
														defaults : {
															labelWidth : 170,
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
																	labelWidth : 130,
																	maxWidth : 150
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : "Wage Base Per Client",
																	name : 'wageBasePerClient',
																	margin : '0 0 0 5',
																	labelWidth : 135,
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
														name : 'isSickTimeAccrual',
														inputValue : 1,
														uncheckedValue : 0,
														labelWidth : 170,
														maxWidth : 200
													}

											]
										} ]

							},
							{
								xtype : 'container',
								layout : 'hbox',
								padding : '0 5 0 0',
								items : [ {
									xtype : 'displayfield',
									fieldLabel : 'Last updated By'
								}, {
									xtype : 'displayfield',
									name : 'updateUser'
								}, {
									xtype : 'displayfield',
									labelSeparator : '',
									margin : '0 0 0 10',
									labelWidth : 15,
									fieldLabel : ' @ '
								}, {
									xtype : 'displayfield',
									margin : '0 0 0 10',
									name : 'updateDatetime'
								}, {
									xtype : 'tbspacer',
									width : 50
								}, {
									xtype : 'displayfield',
									fieldLabel : 'CreatedOn',
									name : 'createdDatetime'
								} ]
							} ]
				});