Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowModel', {
    extend : 'Ext.app.ViewModel',
    requires : ['CapsPay.model.rules.FringeLineDetailWelfareDays'],
    alias : 'viewmodel.rules-fringerulelines-fringerulelinesShifts-viewmodel',
    stores : {
        getFringeLineDetailWelfareDays : {
            model : 'CapsPay.model.rules.FringeLineDetailWelfareDays',
            autoLoad : false,
            proxy : {
                type : 'ajax',
                url : 'fringeRuleLinesController/getFringeLineDetailWelfareDays',
                reader : {
                    type : 'json',
                    rootProperty : ''
                }
            }
        }
    }
});