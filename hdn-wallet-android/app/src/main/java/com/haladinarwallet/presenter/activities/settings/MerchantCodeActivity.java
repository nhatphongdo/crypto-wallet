package com.haladinarwallet.presenter.activities.settings;

import android.support.v7.app.AppCompatActivity;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.widget.ImageButton;
import android.widget.ImageView;

import com.haladinarwallet.R;
import com.haladinarwallet.core.BRCoreKey;
import com.haladinarwallet.tools.qrcode.QRUtils;
import com.haladinarwallet.tools.security.BRKeyStore;
import com.haladinarwallet.wallet.WalletsMaster;
import com.haladinarwallet.wallet.abstracts.BaseWalletManager;

public class MerchantCodeActivity extends AppCompatActivity {

    public static boolean appVisible = false;
    private static MerchantCodeActivity app;

    public static MerchantCodeActivity getApp() {
        return app;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_merchant_code);

        app = this;

        ImageButton backButton = findViewById(R.id.back_button);
        backButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                onBackPressed();
            }
        });

        // Construct qr code
        StringBuilder qrCodeText = new StringBuilder();
        // Append Address
        final BaseWalletManager walletHdnManager = WalletsMaster.getInstance(this).getWalletByIso(this, "HDN");
        qrCodeText.append(walletHdnManager.getAddress());
        qrCodeText.append(";");
        // Append random number to avoid cheating
        byte[] authKey = BRKeyStore.getAuthKey(this);
        String key = BRCoreKey.getAuthPublicKeyForAPI(authKey);
        // 22JJ2uFNRe76ZVAua6mH9tkHKGkppuLnGs2566tQJMamq
        Log.e("key", key);
        qrCodeText.append(key);
        ImageView qrCode = findViewById(R.id.qr_code);
        QRUtils.generateQR(this, qrCodeText.toString(), qrCode);
    }

    @Override
    protected void onResume() {
        super.onResume();
        appVisible = true;
        app = this;
    }

    @Override
    protected void onPause() {
        super.onPause();
        appVisible = false;
    }

    @Override
    public void onBackPressed() {
        super.onBackPressed();
        overridePendingTransition(R.anim.enter_from_left, R.anim.exit_to_right);
    }
}
