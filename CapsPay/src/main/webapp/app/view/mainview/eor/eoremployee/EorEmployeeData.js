/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeData',
{
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container',
			'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-data',
	// added property to get the grid object and form
	// dynamically
	// gridReference : 'eoremployeedataGrid',
	// formReference : 'eoremployeedataForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [
			{
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeDataForm',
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
				items : [
						{
							xtype : 'form',
							border : false,
							reference : 'eorEmployeeDataDetails',
							items : [ {
								xtype : 'container',
								layout : {
									type : 'column',
									pack : 'start'
								},
								items : [
										{
											xtype : 'container',
											layout : 'vbox',
											defaults : {
												labelWidth : 100,
												labelSeparator : ''
											},
											items : [
													{
														xtype : 'hiddenfield',
														hidden : true,
														reference : 'eorEmployeeMasterId',
														name : 'eorEmployeeMasterId'
													},
													{
														xtype : 'hiddenfield',
														hidden : true,
														reference : 'eorEmployeeId',
														name : 'eorEmployeeId'
													},
													{
														xtype : 'textfield',
														hidden : true,
														reference : 'txtUpdateCount',
														name : 'updateCount'
													},
													{
														xtype : 'textfield',
														hidden : true,
														name : 'employeeUpdateCount'
													},
													{
														xtype : 'hiddenfield',
														hidden : true,
														name : 'eorEmployeeCorporationId'
													},
													{
														xtype : 'hiddenfield',
														name : 'isSsnVerified'
													},
													/*{
														xtype : 'textfield',
														fieldLabel : 'SSN',
														maxWidth : 210,
														allowBlank : false,
														maskType : 'ssn',
														maskRe : /[+0-9]/,
														reference : 'txtEmployeeDataSSN',
														name : 'ssn',
														tabIndex: 1
													},*/
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														anchor : '100%',
														width : 280,
														defaults : {
															layout : '100%',
															labelSeparator : ''
														},
														items : [
																{
																	xtype : 'textfield',
																	fieldLabel : 'SSN',
																	maxWidth : 210,
																	labelWidth : 100,
																	allowBlank : false,
																	maskType : 'ssn',
																	maskRe : /[+0-9]/,
																	reference : 'txtEmployeeDataSSN',
																	name : 'ssn',
																	tabIndex: 1
																},
																{
																	xtype : 'displayfield',
																	fieldLabel : 'SSN',
																	fieldCls : 'displayfield-crew',
																	maxWidth : 210,
																	labelWidth : 100,
																	hidden : true,
																	reference : 'dspEmployeeDataSSN'
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Unlock',
																	labelWidth : 40,
																	maxWidth : 90,
																	hidden : true,
																	inputValue : 1,
																	uncheckedValue : 0,
																	margin : '0 0 0 40',
																	name : 'unlockSSN',
																	reference : 'unlockSSN',
																	listeners : {
																		change : 'onCheckedUnlockSSN'
																	}
																} ]
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'Last Name',
														maxWidth : 320,
														maxLength : 45,
														vtype : 'name',
														allowBlank : false,
														name : 'lastName',
														reference : 'txtLastName',
														tabIndex: 2
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Last Name',
														fieldCls : 'displayfield-crew',
														maxWidth : 320,
														maxLength : 45,
														hidden : true,
														reference : 'dspLastName'
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Gender',
														forceSelection : true,
														maxWidth : 210,
														bind : {
															store : '{employeeGenderList}'
														},
														valueField : 'genderId',
														displayField : 'genderName',
														queryMode : 'local',
														allowBlank : false,
														reference : 'cmbGender',
														name : 'gender',
														tabIndex: 3
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Gender',
														fieldCls : 'displayfield-crew',
														maxWidth : 210,
														hidden : true,
														reference : 'dspGender'
													},
													{
														xtype : 'datefield',
														fieldLabel : 'Birth Date',
														maxWidth : 210,
														allowBlank : false,
														format : Helper.getDefaultDateFormat(),
														maxValue : new Date(),
//																		itemId : 'birthDate',
//																		endDateField : 'eorHireDate',
//																		vtype : 'daterange',
														reference : 'dtEmployeeBirthDate',
														name : 'birthDate',
														listeners : {
															change : 'onBirthDateSelect',
															specialkey : 'onBirthDateEnterKeyPressed'
														},
														tabIndex: 4
													},
													{
														xtype : 'textfield',
														fieldLabel : 'Email',
														maxWidth : 320,
														vtype : 'email',
														name : 'email',
														tabIndex: 5
													},
													{
														xtype : 'container',
														layout : 'hbox',
														anchor : '100%',
														defaults : {
															labelSeparator : '',
															labelWidth : 100
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Pay to Agent',
																	inputValue : 1,
																	uncheckedValue : 0,
																	reference : 'cbPayToAgent',
																	name : 'isPayToAgent',
																	tabIndex: 6
																},
																{
																	xtype : 'hiddenfield',
																	fieldLabel : 'Agent Id',
																	hidden : true,
																	reference : 'nfAgentId',
																	name : 'agentId'
																},
																{
																	xtype : 'textfield',
																	fieldLabel : 'Agent Number',
																	labelWidth : 90,
																	margin : '0 0 0 20',
																	maxWidth : 150,
																	bind : {
																		disabled : '{!cbPayToAgent.checked}'
																	},
																	reference : 'nfAgentNumber',
																	name : 'agentNum',
																	listeners : {
																		change : 'onAgentNumberChange',
																		specialkey : 'onAgentNumberEnterClick'
																	},
																	tabIndex: 6
																},
																{
																	xtype : 'button',
																	iconCls : 'magnifier-icon',
																	margin : '0 0 0 5',
																	tooltip : 'Find Agent',
																	bind : {
																		disabled : '{!cbPayToAgent.checked}'
																	},
																	listeners : {
																		click : 'onFindAgentBtnClick'
																	},
																	tabIndex: 6
																} ]
													},
													{

														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Pay Frequency',
														margin : '10 0 0 0',
														forceSelection : true,
														maxWidth : 210,
														valueField : 'payFrequencyId',
														displayField : 'payFrequencyValue',
														value : 'W',
														queryMode : 'local',
														allowBlank : false,
														bind : {
															store : '{garnishmentPayCycleList}'
														},
														name : 'payFrequency',
														tabIndex: 7
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'Home Venue',
														margin : '5 0 0 0',
														maxWidth : 320,
														name : 'homeVenue',
														tabIndex: 8
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Client',
														margin : '5 0 0 0',
														forceSelection : true,
														maxWidth : 320,
														bind : {
															store : '{eorEmployeeClientRehireComboList}'
														},
														listConfig : {
															minWidth : 400
														},
														valueField : 'clientId',
														displayField : 'clientName',
														queryMode : 'local',
														reference : 'clientRehireCombo',
														name : 'clientId',
														listeners : {
															select : 'onClientRehireSelect'
														},
														tabIndex: 9
													},
													{
														xtype : 'displayfield',
														margin : '5 0 0 0',
														fieldLabel : 'Update Userid',
														name : 'userId'
													} ]
										},
										{
											xtype : 'container',
											margin : '0 0 0 10',
											layout : 'vbox',
											defaults : {
												labelWidth : 100,
												labelSeparator : ''
											},
											items : [
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Status',
														forceSelection : true,
														maxWidth : 210,
														bind : {
															store : '{employeeStatusList}'
														},
														valueField : 'statusId',
														displayField : 'statusDescription',
														value : 'A',
														queryMode : 'local',
														allowBlank : false,
														reference : 'cmbEmployeeStatus',
														name : 'employeeStatus',
														listeners : {
															change : 'onEmployeeStatusComboSelect'
														},
														tabIndex: 1
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'First Name',
														maxWidth : 320,
														maxLength : 45,
														vtype : 'name',
														allowBlank : false,
														name : 'firstName',
														reference : 'txtFirstName',
														tabIndex: 2
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'First Name',
														fieldCls : 'displayfield-crew',
														maxWidth : 320,
														maxLength : 45,
														hidden : true,
														reference : 'dspFirstName'
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Citizen Status',
														forceSelection : true,
														maxWidth : 210,
														bind : {
															store : '{employeeCitizenStatusList}'
														},
														valueField : 'citizenId',
														displayField : 'citizenDes',
														queryMode : 'local',
														allowBlank : false,
														reference : 'cmbEmployeeCitizen',
														name : 'citizenStatus',
														tabIndex: 3
													},
													{
														xtype : 'datefield',
														fieldLabel : 'EOR Hire Date',
														maxWidth : 210,
														allowBlank : false,
														format : Helper.getDefaultDateFormat(),
														maxValue : new Date(),
//																		itemId : 'eorHireDate',
//																		vtype : 'daterange',
//																		startDateField : 'birthDate',
														reference : 'dtEorHireDate',
														name : 'eorHireDate',
														listeners : {
															change : 'doBirthDateHireDateCheck'
														},
														tabIndex: 4
													},
													{
														xtype : 'textfield',
														fieldLabel : 'Phone 1',
														maxWidth : 210,
														maskType : 'phone',
														maskRe : /[+0-9]/,
														name : 'phone1',
														tabIndex: 5
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Agent Name',
														reference : 'nfAgentName',
														name : 'agentName',
														tabIndex: 6
													},
													{
														xtype : 'checkbox',
														fieldLabel : 'Expenses on Separate Check',
														labelWidth : 190,
														inputValue : 1,
														uncheckedValue : 0,
														name : 'isExpenseOnSepCheck',
														tabIndex: 7
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'Home Division',
														maxWidth : 320,
														name : 'homeDivision',
														tabIndex: 8
													},
													{
														xtype : 'datefield',
														fieldLabel : 'Client Hire Date',
														maxWidth : 210,
														format : Helper.getDefaultDateFormat(),
														reference : 'dfClientHireDate',
														name : 'clientHireDate',
														tabIndex: 9
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Update Date',
														maxWidth : 320,
														name : 'updateDatetime'
													} ]
										},
										{
											xtype : 'container',
											margin : '0 0 0 10',
											layout : 'vbox',
											defaults : {
												labelWidth : 120,
												labelSeparator : ''
											},
											items : [
													{
														xtype : 'datefield',
														fieldLabel : 'Term Date',
														disabled : true,
														maxWidth : 230,
														format : Helper
																.getDefaultDateFormat(),
														reference : 'dtTermDate',
														name : 'termDate',
														tabIndex: 1
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'MI',
														labelAlign : 'right',
														maxWidth : 150,
														maxLength : 2,
														name : 'middleInitial',
														tabIndex: 2
													},
													{
														xtype : 'container',
														layout : 'hbox',
														anchor : '100%',
														defaults : {
															labelSeparator : '',
															labelWidth : 120
														},
														items : [
																{
																	xtype : 'combo',
																	selectOnFocus : true,
																	fieldLabel : 'Employee Type',
																	forceSelection : true,
																	maxWidth : 320,
																	bind : {
																		store : '{employeeTypeComboList}'
																	},
																	listConfig : {
																		minWidth : 500
																	},
																	valueField : 'employeeTypeId',
																	displayField : 'employeeTypeDescription',
																	queryMode : 'local',
																	allowBlank : false,
																	reference : 'cmbEorDataEmployeeType',
																	name : 'employeeTypeId',
																	listeners : {
																		change : 'onEmployeeTypeComboSelect'
																	},
																	tabIndex: 3
																},
																{
																	xtype : 'datefield',
																	fieldLabel : 'NRA Expiry Date',
																	margin : '0 0 0 20',
																	labelWidth : 100,
																	maxWidth : 210,
																	format : Helper.getDefaultDateFormat(),
																	hidden : true,
																	reference : 'dfNraExpiryDate',
																	name : 'nraExpiryDate',
																	tabIndex: 3
																} ]
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Ethnicity',
														forceSelection : true,
														margin : '5 0 0 0',
														maxWidth : 320,
														bind : {
															store : '{employeeEthnicityList}'
														},
														valueField : 'idEthnicity',
														displayField : 'valueEthnicity',
														queryMode : 'local',
														name : 'ethnicity',
														tabIndex: 4
													},
													{
														xtype : 'textfield',
														fieldLabel : 'Phone 2',
														maxWidth : 230,
														margin : '5 0 0 0',
														maskType : 'phone',
														maskRe : /[+0-9]/,
														name : 'phone2',
														tabIndex: 5
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'Warning',
														margin : '5 0 0 0',
														maxWidth : 320,
														name : 'warningMessage',
														tabIndex: 6
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'Check Memo',
														margin : '5 0 0 0',
														maxWidth : 320,
														name : 'checkMemo',
														tabIndex: 7
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'Home Department',
														margin : '5 0 0 0',
														maxWidth : 320,
														name : 'homeDepartment',
														tabIndex: 8
													},
													{
														xtype : 'datefield',
														fieldLabel : 'Rehire Date',
														margin : '5 0 0 0',
														format : Helper.getDefaultDateFormat(),
														maxWidth : 230,
														reference : 'dtRehireDate',
														name : 'rehireDate',
														tabIndex: 9
													} ]
										} ]
							} ]
						},

						// Permanent Address
						{
							xtype : 'panel',
							title : 'Permanent Address',
							tools : [ {
								type : 'restore',
								callback : function() {
									// show help here
								}
							} ],
							items : [ {
								xtype : 'form',
								border : false,
								reference : 'eorEmployeeDataPRForm',
								items : [ {
									xtype : 'container',
									margin : '5 0 0 0',
									layout : {
										type : 'column',
										pack : 'start'
									},
									items : [
											{
												xtype : 'container',
												layout : 'vbox',
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'hiddenfield',
															fieldLabel : 'Permanent EorEmployeeAddress Id',
															name : 'pEorEmployeeAddressId'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Address 1',
															maxWidth : 320,
															allowBlank : false,
															name : 'pAddressLine1',
															tabIndex: 10
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'City',
															maxWidth : 320,
															allowBlank : false,
															name : 'pCity',
															tabIndex: 11
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Zip',
															maxWidth : 320,
															reference : 'pZip',
															name : 'pZip',
															tabIndex: 12
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Update Userid',
															name : 'pUserId'
														} ]
											},
											{
												xtype : 'container',
												margin : '0 0 0 10',
												layout : 'vbox',
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'customtextfield',
															fieldLabel : 'Address 2',
															maxWidth : 320,
															name : 'pAddressLine2',
															tabIndex: 10
														},
														{
															xtype : 'container',
															layout : 'hbox',
															anchor : '100%',
															defaults : {
																labelSeparator : '',
																labelWidth : 100
															},
															items : [
																	{
																		xtype : 'combo',
																		selectOnFocus : true,
																		fieldLabel : 'State',
																		forceSelection : true,
																		maxWidth : 160,
																		allowBlank : false,
																		bind : {
																			store : '{stateComboList}'
																		},
																		listConfig : {
																			minWidth : 300
																		},
																		valueField : 'state',
																		displayField : 'state',
																		tpl : Ext.create(
																						'Ext.XTemplate',
																						'<tpl for=".">',
																						'<div class="x-boundlist-item">',
																						'{state} - {name}',
																						'</div>',
																						'</tpl>'),
																		queryMode : 'local',
																		reference : 'stateCombo',
																		name : 'pState',
																		tabIndex: 11
																	},
																	{
																		xtype : 'combo',
																		selectOnFocus : true,
																		fieldLabel : 'Country',
																		margin : '0 0 0 10',
																		labelWidth : 60,
																		forceSelection : true,
																		maxWidth : 210,
																		bind : {
																			store : '{countryList}'
																		},
																		valueField : 'iso',
																		displayField : 'name',
																		value : 'US',
																		queryMode : 'local',
																		reference : 'pCountry',
																		name : 'pCountry',
																		listeners : {
																			select : 'onCountryComboSelect'
																		},
																		tabIndex: 11
																	} ]
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Address Geocode',
															margin : '5 0 0 0',
															maxWidth : 320,
															name : 'pAddressGeocode'
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Update Date',
															maxWidth : 320,
															name : 'pUpdateDatetime'
														} ]
											} ]
								} ]
							} ]
						},
						{
							xtype : 'tbspacer',
							height : 1
						},

						// Mailing Address
						{
							xtype : 'panel',
							title : 'Mailing Address',
							useArrows : true,
							collapsible : true,
							collapsed : true,
							tools : [ {
								type : 'restore',
								callback : function() {
									// show help here
								}
							} ],
							items : [ {
								xtype : 'form',
								border : false,
								reference : 'eorEmployeeDataMailingForm',
								items : [ {
									xtype : 'container',
									margin : '5 0 0 0',
									layout : {
										type : 'column',
										pack : 'start'
									},
									items : [
											{
												xtype : 'container',
												layout : 'vbox',
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'hiddenfield',
															fieldLabel : 'Mailing EorEmployeeAddress Id',
															name : 'mailingEorEmployeeAddressId'
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Address 1',
															maxWidth : 320,
															reference : 'mailingAddressLine1',
															name : 'mailingAddressLine1',
															tabIndex: 12																
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'City',
															maxWidth : 320,
															reference : 'mailingCity',
															name : 'mailingCity',
															tabIndex: 13
														},
														{
															xtype : 'customtextfield',
															fieldLabel : 'Zip',
															maxWidth : 320,
															reference : 'mailingZip',
															name : 'mailingZip',
															tabIndex: 14
														},
												/*		{
															xtype : 'displayfield',
															cls : 'eorEmpDisplayfieldCls'
														},*/
														{
															xtype : 'displayfield',
															fieldLabel : 'Update Userid',
															margin : '23 0 0 0',
															name : 'mailingUserId'
														} ]
											},
											{
												xtype : 'container',
												margin : '0 0 0 10',
												layout : 'vbox',
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'customtextfield',
															fieldLabel : 'Address 2',
															maxWidth : 320,
															name : 'mailingAddressLine2',
															tabIndex: 12
														},
														{
															xtype : 'container',
															layout : 'hbox',
															anchor : '100%',
															defaults : {
																labelSeparator : '',
																labelWidth : 100
															},
															items : [
																	{
																		xtype : 'combo',
																		selectOnFocus : true,
																		fieldLabel : 'State',
																		forceSelection : true,
																		maxWidth : 160,
																		bind : {
																			store : '{stateComboMailingList}'
																		},
																		listConfig : {
																			minWidth : 300
																		},
																		valueField : 'state',
																		displayField : 'state',
																		tpl : Ext.create(
																						'Ext.XTemplate',
																						'<tpl for=".">',
																						'<div class="x-boundlist-item">',
																						'{state} - {name}',
																						'</div>',
																						'</tpl>'),
																		queryMode : 'local',
																		reference : 'stateComboMailing',
																		name : 'mailingState',
																		tabIndex: 13
																	},
																	{
																		xtype : 'combo',
																		selectOnFocus : true,
																		fieldLabel : 'Country',
																		margin : '0 0 0 10',
																		labelWidth : 60,
																		forceSelection : true,
																		maxWidth : 210,
																		bind : {
																			store : '{countryList}'
																		},
																		valueField : 'iso',
																		displayField : 'name',
																		value : 'US',
																		queryMode : 'local',
																		reference : 'mailingCountry',
																		name : 'mailingCountry',
																		listeners : {
																			select : 'onCountryComboMailingSelect'
																		},
																		tabIndex: 13
																	} ]
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Address Geocode',
															margin : '5 0 0 0',
															maxWidth : 320,
															name : 'mailingAddressGeocode'
														},
														{
															xtype : 'checkbox',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'isMailingActive',
															name : 'mailingIsMailingActive',
															boxLabel : 'Is Active',
															tabIndex: 14
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Update Date',
															maxWidth : 320,
															name : 'mailingUpdateDatetime'
														} ]
											} ]
								} ]
							} ]
						},
						{
							xtype : 'tbspacer',
							height : 1
						},
						// W4 Federal Data
						{
							xtype : 'panel',
							title : 'W4 Federal data',
							reference : 'feldsetW4Federal',
							items : [ {
								xtype : 'form',
								border : false,
								reference : 'eorEmployeeDataFederalForm',
								items : [ {
									xtype : 'container',
									margin : '5 0 0 0',
									layout : {
										type : 'column',
										pack : 'start'
									},
									items : [
											{
												xtype : 'container',
												layout : 'vbox',
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'hiddenfield',
															fieldLabel : 'EorEmployee W4Fed Id',
															name : 'eorEmployeeW4FederalId'
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Filing Status',
															forceSelection : true,
															maxWidth : 320,
															bind : {
																store : '{filingStatusList}',
																disabled : '{rfLookIRSStatus.checked}'
															},
															valueField : 'filingStatus',
															displayField : 'filingStatusDesc',
															value : '1',
															queryMode : 'local',
															name : 'w4FederalFilingStatus',
															reference : 'cmbFilingStatus',
															listeners : {
																select : 'onFilingComboSelect'
															},
															tabIndex: 15
														},
														{
															xtype : 'customnumberfield',
															fieldLabel : 'Additional Wh',
															maxWidth : 210,
															reference : 'nfAdditionalWh',
															name : 'w4FederalAdditionalWh',
															tabIndex: 16
														},
														{
															xtype : 'checkbox',
															fieldLabel : 'Sui Res State',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'cbSuiResState',
															name : 'w4FederalIsSuiResState',
															tabIndex: 17
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Effective Date',
															value : Ext.util.Format.date(new Date(),'m/d/Y'),
															// format : Helper.getDefaultDateFormat(),
															maxWidth : 320,
															name : 'w4FederalEffectiveDate'
														} ]
											},
											{
												xtype : 'container',
												margin : '0 0 0 10',
												layout : 'vbox',
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'customnumberfield',
															fieldLabel : 'Num Allowances',
															hideTrigger : true,
															maxWidth : 210,
//																			disabled : true,
															decimalPrecision : 0,
															reference : 'nfNumAllowances',
															name : 'w4FederalNumAllowances',
															tabIndex: 15
														},
														{
															xtype : 'checkbox',
															fieldLabel : 'Fwt Exempt',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'cbFwtExempt',
															name : 'w4FederalIsFwtExempt',
															tabIndex: 16,
															listeners : {
																change : 'onSelectFwtExpirty'
															}
														},
														{
															xtype : 'checkbox',
															fieldLabel : 'Specify Sui State',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'cbSpecifySuiState',
															name : 'w4FederalIsSpecifySuiState',
															tabIndex: 17
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Update UserId',
															maxWidth : 320,
															name : 'w4FederalUserId'
														} ]
											},
											{
												xtype : 'container',
												margin : '0 0 0 10',
												layout : 'vbox',
												defaults : {
													labelWidth : 100,
													labelSeparator : ''
												},
												items : [
														{
															xtype : 'checkbox',
															fieldLabel : 'Lock IRS Status',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'rfLookIRSStatus',
															name : 'w4FederalIsIrsStatusLock',
															listeners : {
																change : 'onLookIRSStatusChange'
															},
															tabIndex: 15
														},
														{
															xtype : 'datefield',
															fieldLabel : 'Exempt Expiry',
															maxWidth : 210,
															format : Helper.getDefaultDateFormat(),
															reference : 'dtExemptExpiry',
															name : 'w4FederalExemptExpiry',
															tabIndex: 16
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															fieldLabel : 'Sui State',
															valueField : 'state',
															displayField : 'name',
															queryMode : 'local',
															forceSelection : true,
															maxWidth : 210,
															bind : {
																store : '{stateList}'
															},
															listConfig : {
																minWidth : 200
															},
															reference : 'cmbSuiState',
															name : 'w4FederalSuiState',
															tabIndex: 17
														},
														{
															xtype : 'displayfield',
															fieldLabel : 'Update Date',
															maxWidth : 320,
															name : 'w4FederalUpdateDatetime'
														} ]
											} ]
								} ]
							} ]
						} ]
			},
			{
				xtype : 'tbspacer',
				height : 1
			},
			{
				xtype : 'panel',
				title : 'Notes',
				layout : {
					type : 'vbox',
					pack : 'start'
				},
				items : [
						{
							xtype : 'grid',
							reference : 'eorEmployeeDataNoteGrid',
							modelName : 'CapsPay.model.common.Notes',
							margin : '10 0 0 5',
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
								minWidth : 120
							}, {
								text : 'Date',
								dataIndex : 'updateDatetime',
								minWidth : 120
							} ],
							bind : {
								store : '{eorEmployeeDataNoteList}'
							},
							flex : 1,
							split : true,
							listeners : {
								itemclick : 'onEorEmployeeDataNoteSelection'
							}
						},
						{

							xtype : 'form',
							border : false,
							reference : 'eorEmployeeDataNoteForm',
							url : 'noteController/saveOrUpdateNote',
							items : [{
							xtype : 'fieldcontainer',
							margin : '5 0 0 0',
							layout : {
								type : 'hbox',
								pack : 'center'
							},
							items : [ {
								xtype : 'button',
								text : 'Add / Update',
								handler : 'onAddUpdateEorEmployeeDataNoteBtnClick'// onSaveBtnClick
							}, {
								xtype : 'button',
								text : 'Clear',
								margin : '0 0 0 10',
								handler : 'onClearEorEmployeeDataNoteBtnClick'
							}, {
								xtype : 'button',
								text : 'Delete',
								margin : '0 0 0 10',
								disabled : true,
								reference : 'deleteEorEmployeeDataNote',
								handler : 'onDeleteEorEmployeeDataNoteBtnClick'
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
							allowBlank : false,
							// margin : '5 0 0 0',
							width : '70%',
							height : '20',
							name : 'note',
							tabIndex: 18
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
			} ]
});