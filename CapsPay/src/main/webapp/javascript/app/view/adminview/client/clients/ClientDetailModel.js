/**
 * Client - clients detail viewmodel
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.client.clients.ClientDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.client.Clients' ],
	alias : 'viewmodel.client-clientdetail-viewmodel',
	stores : {
		/*Clients store declaration*/
		clientList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		clietTypeList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		trackingKeySetList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		defaultDepartmentList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		reportGroupList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		diskFormatList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		costGroupList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		clientParentList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		capsCoordinatorList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		defaultProjectSpecialRuleList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		timecardSOWList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		producersWeekSOWList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		premiumOTList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		billingPoolList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		productLineList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		wcGroupList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		checkSubDetailList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		},
		creditTermsList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Clients.json',
				reader : {
					type : 'json',
					rootProperty : 'Clients'
				}
			}
		}

	}
});