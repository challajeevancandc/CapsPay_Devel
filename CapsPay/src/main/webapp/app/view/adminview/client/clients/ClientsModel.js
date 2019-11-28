/**
 * Client - clients viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.client.clients.ClientsModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.client.Clients', 'CapsPay.model.system.LookUpTable', 'CapsPay.model.system.TrackingKeySet', 'CapsPay.model.reports.ReportGroup', 'CapsPay.model.setup.DiskFormat', 'CapsPay.model.setup.CostGroup', 'CapsPay.model.setup.WcGroup', 'CapsPay.model.setup.ClientBillingPool',
			'CapsPay.model.setup.ProductLine', 'CapsPay.model.client.ParentClient', 'CapsPay.model.client.ClientProdCoHierarchy'],
	alias : 'viewmodel.client-clients-viewmodel',
	stores : {
		/* Clients store declaration */
		clientList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [{
				property : 'clientName',
				direction : 'asc'
			}],
			proxy : {
				type : 'ajax',
				url : 'clientsController/getClientsList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortOrder',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'data',
					totalProperty : 'total'
				}
			}
		},
		ccProdNumberList : {
			model : 'CapsPay.model.client.ClientProdCoHierarchy',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientController/getProdCoNumbers',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// client Type combo list from lookup by CLIENT-TYPE
		clientTypeComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'CLIENT-TYPE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		trackingKeySetComboList : {
			model : 'CapsPay.model.system.TrackingKeySet',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'trackingKeySetController/getTrackingKeySetComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		defaultDepartmentComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'AM-DEPARTMENT'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		reportGroupComboList : {
			model : 'CapsPay.model.reports.ReportGroup',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupController/getReportGroupComboWithDetailList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		diskFormatComboList : {
			model : 'CapsPay.model.setup.DiskFormat',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'diskFormatController/getDiskFormatComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Cost group combo
		costGroupComboList : {
			model : 'CapsPay.model.setup.CostGroup',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costGroupController/getCostGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientParentComboList : {
			model : 'CapsPay.model.client.ParentClient',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientController/clientHeaderComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectSpecialRuleComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'PROJECT-SPECIAL-RULE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		timecardSOWComboList : {
			fields : ['timeCardSow', 'timecardSOWDescription'],
			data : [{
				"timeCardSow" : "ANY",
				"timecardSOWDescription" : "ANY - Allow any day as Start Of Week"
			}, {
				"timeCardSow" : "SUNPRIOR",
				"timecardSOWDescription" : "SUNPRIOR - Allow any day, but use prior Sunday as Start of Week"
			}, {
				"timeCardSow" : "SUNONLY",
				"timecardSOWDescription" : "SUNONLY - Only allow Sundays as Start Of Week"
			}, {
				"timeCardSow" : "MONONLY",
				"timecardSOWDescription" : "MONONLY - Only allow Mondays as Start Of Week"
			}
			// ...
			]
		},
		producersWeekSOWComboList : {
			fields : ['producersWeekSow', 'producersWeekSOWDesc'],
			data : [{
				"producersWeekSow" : " ",
				"producersWeekSOWDesc" : " "
			}, {
				"producersWeekSow" : "ANY",
				"producersWeekSOWDesc" : "ANY - Allow any day as Start Of Producer's Week"
			}, {
				"producersWeekSow" : "SUNONLY",
				"producersWeekSOWDesc" : "SUNONLY - Only allow Sundays as Start Of Producer's Week"
			}, {
				"producersWeekSow" : "MONONLY",
				"producersWeekSOWDesc" : "MONONLY - Only allow Mondays as Start Of Producer's Week"
			}
			// ...
			]
		},
		premiumOTComboList : {
			fields : ['premiumOT', 'premiumOTDesc'],
			data : [{
				"premiumOT" : "1",
				"premiumOTDesc" : "No Premium OT allowed"
			}, {
				"premiumOT" : "0",
				"premiumOTDesc" : "Original Premium OT allowed"
			}, {
				"premiumOT" : "2",
				"premiumOTDesc" : "New Premium OT via multipliers allowed"
			}
			// ...
			]
		},
		clientBillingPoolComboList : {
			model : 'CapsPay.model.setup.ClientBillingPool',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientBillingPoolController/getClientBillingPoolComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		productLineComboList : {
			model : 'CapsPay.model.setup.ProductLine',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'productLineController/getProductLineComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		wcGroupComboList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupController/getWcGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		checkSubDetailComboList : {
			fields : ['checkStubId', 'checkStubType'],
			data : [{
				"checkStubId" : "none",
				"checkStubType" : "None"
			}, {
				"checkStubId" : "weeklycc",
				"checkStubType" : "Weekly with CC"
			}, {
				"checkStubId" : "dailywo",
				"checkStubType" : "Daily no CC"
			}, {
				"checkStubId" : "dailycc",
				"checkStubType" : "Daily with CC"
			}, {
				"checkStubId" : "feature",
				"checkStubType" : "Feature"
			}
			// ...
			]
		},
		creditTermsComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'CLIENT_PAYMENT_TERMS'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		trainingTrustLimitYearList : {
			fields : ['trainingTrustLimitYear', 'trainingTrustLimitMetYear'],
			data : [{
				"trainingTrustLimitYear" : "2014",
				"trainingTrustLimitMetYear" : "2014"
			}, {
				"trainingTrustLimitYear" : "2015",
				"trainingTrustLimitMetYear" : "2015"
			}, {
				"trainingTrustLimitYear" : "2016",
				"trainingTrustLimitMetYear" : "2016"
			}, {
				"trainingTrustLimitYear" : "2017",
				"trainingTrustLimitMetYear" : "2017"
			}, {
				"trainingTrustLimitYear" : "2018",
				"trainingTrustLimitMetYear" : "2018"
			}, {
				"trainingTrustLimitYear" : "2019",
				"trainingTrustLimitMetYear" : "2019"
			}, {
				"trainingTrustLimitYear" : "2020",
				"trainingTrustLimitMetYear" : "2020"
			}, {
				"trainingTrustLimitYear" : "2020",
				"trainingTrustLimitMetYear" : "2020"
			}, {
				"trainingTrustLimitYear" : "2021",
				"trainingTrustLimitMetYear" : "2021"
			}, {
				"trainingTrustLimitYear" : "2022",
				"trainingTrustLimitMetYear" : "2022"
			}, {
				"trainingTrustLimitYear" : "2023",
				"trainingTrustLimitMetYear" : "2023"
			}, {
				"trainingTrustLimitYear" : "2024",
				"trainingTrustLimitMetYear" : "2024"
			}, {
				"trainingTrustLimitYear" : "2025",
				"trainingTrustLimitMetYear" : "2025"
			}, {
				"trainingTrustLimitYear" : "2026",
				"trainingTrustLimitMetYear" : "2026"
			}, {
				"trainingTrustLimitYear" : "2027",
				"trainingTrustLimitMetYear" : "2027"
			}, {
				"trainingTrustLimitYear" : "2028",
				"trainingTrustLimitMetYear" : "2028"
			}, {
				"trainingTrustLimitYear" : "2029",
				"trainingTrustLimitMetYear" : "2029"
			}, {
				"trainingTrustLimitYear" : "2030",
				"trainingTrustLimitMetYear" : "2030"
			}, {
				"trainingTrustLimitYear" : "2031",
				"trainingTrustLimitMetYear" : "2031"
			}, {
				"trainingTrustLimitYear" : "2032",
				"trainingTrustLimitMetYear" : "2032"
			}, {
				"trainingTrustLimitYear" : "2033",
				"trainingTrustLimitMetYear" : "2033"
			}, {
				"trainingTrustLimitYear" : "2034",
				"trainingTrustLimitMetYear" : "2034"
			}, {
				"trainingTrustLimitYear" : "2035",
				"trainingTrustLimitMetYear" : "2035"
			}, {
				"trainingTrustLimitYear" : "2036",
				"trainingTrustLimitMetYear" : "2036"
			}, {
				"trainingTrustLimitYear" : "2037",
				"trainingTrustLimitMetYear" : "2037"
			}, {
				"trainingTrustLimitYear" : "2038",
				"trainingTrustLimitMetYear" : "2038"
			}, {
				"trainingTrustLimitYear" : "2039",
				"trainingTrustLimitMetYear" : "2039"
			}, {
				"trainingTrustLimitYear" : "2040",
				"trainingTrustLimitMetYear" : "2040"
			}, {
				"trainingTrustLimitYear" : "2041",
				"trainingTrustLimitMetYear" : "2041"
			}, {
				"trainingTrustLimitYear" : "2042",
				"trainingTrustLimitMetYear" : "2042"
			}, {
				"trainingTrustLimitYear" : "2043",
				"trainingTrustLimitMetYear" : "2043"
			}, {
				"trainingTrustLimitYear" : "2044",
				"trainingTrustLimitMetYear" : "2044"
			}, {
				"trainingTrustLimitYear" : "2045",
				"trainingTrustLimitMetYear" : "2045"
			}, {
				"trainingTrustLimitYear" : "2046",
				"trainingTrustLimitMetYear" : "2046"
			}, {
				"trainingTrustLimitYear" : "2047",
				"trainingTrustLimitMetYear" : "2047"
			}, {
				"trainingTrustLimitYear" : "2048",
				"trainingTrustLimitMetYear" : "2048"
			}, {
				"trainingTrustLimitYear" : "2049",
				"trainingTrustLimitMetYear" : "2049"
			}, {
				"trainingTrustLimitYear" : "2050",
				"trainingTrustLimitMetYear" : "2050"
			}]
		}

	}
});