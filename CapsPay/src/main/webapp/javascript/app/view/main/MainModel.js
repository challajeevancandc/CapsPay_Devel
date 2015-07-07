/**
 * This class is the view model for the Main view of the application.
 */
Ext
		.define(
				'CapsPay.view.main.MainModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.NavigationMenuList',
							'CapsPay.model.common.Country',
							'CapsPay.model.common.State',
							'CapsPay.model.eor.Eor',
							'CapsPay.model.setup.Contracts',
							'CapsPay.model.system.Location',
							'CapsPay.model.setup.Office',
							'CapsPay.model.system.WorkStatus',
							'CapsPay.model.setup.BenefitGroup',
							'CapsPay.model.system.HolidayDefinition'],
					alias : 'viewmodel.main',
					data : {
						name : 'CapsPay'
					},
					stores : {
						NavigationMenuList : {
							type : 'tree',
							model : 'CapsPay.model.NavigationMenuList',
							autoLoad : true,
							rootVisible : false,
							defaultRootProperty : 'children',
							// defaultRootText:'Admin App',
							root : {
								text : 'CapsPay'
							}
						},

						themesList : {
							model : 'CapsPay.model.ComboModel',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : CapsPay.util.Helper.getServicePath()
										+ 'ThemeList.json',
								reader : {
									type : 'json',
									rootProperty : 'Themes'
								}
							}
						},
						// For Country combo list
						countryList : {
							model : 'CapsPay.model.common.Country',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getCountryList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for State combo list
						stateList : {
							model : 'CapsPay.model.common.State',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getStateList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for contract name combo list
						contractList : {
							model : 'CapsPay.model.setup.Contracts',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getContractsList',
								extraParams : {
									filterByParam : 'deleted',
									orderByParam1 : 'contractName',
									orderByParam2 : 'contractType'

								},
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for contract type combo list
						contractTypeList : {
							model : 'CapsPay.model.ComboModel',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getContractTypeList',
								extraParams : {
									filterByParam : 'CONTRACT-TYPE'
								},
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for location combo list
						locationCodeList : {
							model : 'CapsPay.model.system.Location',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getLocationList',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},
						// for office combo list
						officeList : {
							model : 'CapsPay.model.setup.Office',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getOfficeList',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},
						// for Work Status List By Distinct Status
						WorkStatusListByDistinctStatus : {
							model : 'CapsPay.model.system.WorkStatus',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getWorkStatusListByDistinctStatus',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},
						// for BenefitGroup List
						benefitGroupList : {
							model : 'CapsPay.model.setup.BenefitGroup',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getBenefitGroupList',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},
						// for holiday definition combo list
						holidayList : {
							model : 'CapsPay.model.system.HolidayDefinition',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'commonController/getHolidayList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for Prod List
						prodList : {
							fields : [ 'prodValue', 'prodDescription' ],
							data : [ {
								"prodValue" : "On",
								"prodDescription" : "On Prod"
							}, {
								"prodValue" : "Off",
								"prodDescription" : "Off Prod"
							}
							// ...
							]
						},
						// for Day Number Combo list
						dayNumberList : {
							fields : [ 'dayNumber', 'description' ],
							data : [ {
								"dayNumber" : "5",
								"description" : "Days 1 - 5"
							}, {
								"dayNumber" : "5X",
								"description" : "Day 5"
							}, {
								"dayNumber" : "6",
								"description" : "Day 6"
							}, {
								"dayNumber" : "7",
								"description" : "Day 7"
							}
							// ...
							]
						},
						eorList : {
							model : 'CapsPay.model.eor.Eor',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'eorController/getEorComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},

					}
				// TODO - add data, formulas and/or methods to support your view
				});