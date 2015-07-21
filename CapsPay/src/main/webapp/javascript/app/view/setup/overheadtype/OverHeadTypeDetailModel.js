/**
 * Admin's setup - Over Head Type detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.overheadtype.OverHeadTypeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.setup.OverHeadType' ],
					alias : 'viewmodel.setup-overheadtypedetail-viewmodel',
					stores : {
						/* Over Head Type store declaration */
						setupOverheadTypeList : {
							model : 'CapsPay.model.setup.OverHeadType',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'overheadTypeController/getOverheadTypeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});