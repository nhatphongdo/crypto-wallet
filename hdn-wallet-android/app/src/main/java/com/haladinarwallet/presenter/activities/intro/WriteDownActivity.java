package com.haladinarwallet.presenter.activities.intro;

import android.content.res.Configuration;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.ImageButton;

import com.haladinarwallet.R;
import com.haladinarwallet.presenter.activities.util.BRActivity;
import com.haladinarwallet.presenter.interfaces.BRAuthCompletion;
import com.haladinarwallet.tools.animation.UiUtils;
import com.haladinarwallet.tools.security.AuthManager;
import com.haladinarwallet.tools.security.PostAuth;
import com.haladinarwallet.tools.util.BRConstants;
import com.haladinarwallet.wallet.WalletsMaster;
import com.haladinarwallet.wallet.abstracts.BaseWalletManager;

public class WriteDownActivity extends BRActivity {
    private static final String TAG = WriteDownActivity.class.getName();
    public static final String EXTRA_VIEW_REASON = "com.haladinarwallet.EXTRA_VIEW_REASON";

    public enum ViewReason {
        /* Activity was shown because a new wallet was created. */
        NEW_WALLET(0),

        /* Activity was shown from settings.  */
        SETTINGS(1),

        /* Invalid reason.  */
        ERROR(-1);

        private int mValue;

        ViewReason(int value) {
            mValue = value;
        }

        public int getValue() {
            return mValue;
        }

        public static ViewReason valueOf(int value) {
            for (ViewReason viewReason : values()) {
                if (viewReason.getValue() == value) {
                    return viewReason;
                }
            }
            return null;
        }
    }


    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_write_down);

        Button writeButton = findViewById(R.id.button_write_down);
        ImageButton close = findViewById(R.id.close_button);
        final ViewReason viewReason = ViewReason.valueOf(getIntent().getIntExtra(EXTRA_VIEW_REASON, ViewReason.ERROR.getValue()));

        close.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                switch (viewReason) {
                    case NEW_WALLET:
                        UiUtils.startBreadActivity(WriteDownActivity.this, false);
                        break;
                    case SETTINGS:
                        // Fall through
                    default:
                        onBackPressed();
                        break;
                }
            }
        });

        ImageButton faq = findViewById(R.id.faq_button);
        faq.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                BaseWalletManager wm = WalletsMaster.getInstance(WriteDownActivity.this).getCurrentWallet(WriteDownActivity.this);
                UiUtils.showSupportFragment(WriteDownActivity.this, BRConstants.FAQ_PAPER_KEY, wm);

            }
        });
        writeButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                AuthManager.getInstance().authPrompt(WriteDownActivity.this, null,
                        getString(R.string.VerifyPin_continueBody), true, false, new BRAuthCompletion() {
                            @Override
                            public void onComplete() {
                                PostAuth.getInstance().onPhraseCheckAuth(WriteDownActivity.this, false);
                            }

                            @Override
                            public void onCancel() {

                            }
                        });
            }
        });

        if ((getResources().getConfiguration().screenLayout & Configuration.SCREENLAYOUT_SIZE_MASK) < Configuration.SCREENLAYOUT_SIZE_XLARGE) {
            findViewById(R.id.gradient_layout).setVisibility(View.GONE);
        }
    }

    @Override
    public void onBackPressed() {
        super.onBackPressed();
        overridePendingTransition(R.anim.fade_up, R.anim.exit_to_bottom);
    }

}
