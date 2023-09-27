/**
 * This class is the view model for the setup's State Min Call detail view of the application.
 * 
 * @author varun.malempati
 */
Ext.define('CapsPay.view.adminview.setup.statemincall.StateMinCallModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-statemincall-viewmodel',
	requires : ['CapsPay.model.setup.StateMinCall'],
	stores : {
		setupStateMinCall : {
			model : 'CapsPay.model.setup.StateMinCall',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'stateMinCallController/getStateMinCallList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
		unionLocalList : {
			model : 'CapsPay.model.setup.Union',
			// fields : [{name : 'unionId'},{name : 'unionLocalId'},{name : 'parentUnion'},{name : 'description'}],
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});