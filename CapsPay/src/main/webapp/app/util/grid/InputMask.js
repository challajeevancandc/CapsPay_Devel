Ext.define('CapsPay.util.grid.InputMask', {
    extend: 'Ext.plugin.Abstract',
    alias: 'plugin.inputmask',
    init: function (cmp) {
        this.setCmp(cmp);
        cmp.on('render', this.onRender, this);
        cmp.getActualValue = function () {
            return cmp.actualValue;
        };
    },
    onRender: function () {
        var cmp = this.getCmp();
        cmp.actualValue = '';
        cmp.inputEl.on('keyup', this.keyup, this);
         //cmp.inputEl.on('change', this.onInput, this);
    },
    keyup: function (event) {
        var key = event.event.key;
        if (key == 'Backspace' || key == 'Delete') {
            this.onInput(true);
        } else if(key >= 0 && key <= 9){
            this.onInput(false);
        }
    },
    onInput: function (isDeleteOrBackspace) {
        var cmp = this.getCmp();
        if (isDeleteOrBackspace) {
            if(cmp.getValue() == ""){
                cmp.actualValue = '';
            }else{
                cmp.actualValue = cmp.actualValue.slice(0, -1);
            }
        } else {
            // Otherwise, add the last input character to actualValue
            cmp.actualValue = cmp.actualValue + cmp.getValue().slice(-1);
        }
        if (cmp.getValue().replaceAll('-', '').length < 10) {
            var maskedValue = '';
            switch (cmp.rawValue.replaceAll('-', '').length) {
                case 0:
                    break;
                case 1:
                    maskedValue = 'X';
                    break;
                case 2:
                    maskedValue = 'XX';
                    break;
                case 3:
                    maskedValue = 'XXX';
                    break;
                case 4:
                    maskedValue = 'XXX-X';
                    break;
                case 5:
                    maskedValue = 'XXX-XX';
                    break;
                case 6:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-1);
                    break;
                case 7:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-2);
                    break;
                case 8:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-3);
                    break;
                case 9:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-4);
                    break;
                default:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-4);
                    break;
            }
            cmp.setValue(maskedValue);
        } else {
            cmp.setValue(cmp.getValue().slice(0, -1));
        }
    },change: function (cmp, newValue, oldValue, eOpts) {
        var cmp = this.getCmp();
        cmp.setValue(cmp.getValue().replaceAll('-', ''));
    },
    //add constructor
    constructor: function (config) {
        this.initConfig(config);
    },
    //add 0-param constructor
    constructor: function () {
        this.initConfig();
    }
});
