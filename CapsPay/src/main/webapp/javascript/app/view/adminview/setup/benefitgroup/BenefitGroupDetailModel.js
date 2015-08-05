/**
 * Admin's setup - Benefit Group detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.benefitgroup.BenefitGroupDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.setup.BenefitGroup' ],
					alias : 'viewmodel.setup-benefitgroupdetail-viewmodel',
					stores : {
						/* Benefit Group store declaration */
						setupBenefitGroupList : {
							model : 'CapsPay.model.setup.BenefitGroup',
							autoLoad : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'benefitGroupController/getBenefitGroupList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});