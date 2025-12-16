package com.haladinarwallet.presenter.activities;

import android.content.Intent;
import android.support.v7.app.AppCompatActivity;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.ImageButton;
import android.widget.TextView;

import com.haladinarwallet.BuildConfig;
import com.haladinarwallet.R;
import com.haladinarwallet.presenter.activities.settings.ConverterActivity;
import com.haladinarwallet.presenter.activities.settings.MerchantCodeActivity;
import com.haladinarwallet.presenter.activities.settings.SettingsActivity;
import com.haladinarwallet.presenter.activities.util.BRActivity;
import com.haladinarwallet.tools.animation.UiUtils;
import com.haladinarwallet.tools.util.BRConstants;
import com.platform.HTTPServer;

public class MenuActivity extends BRActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_menu);

        ImageButton closeButton = findViewById(R.id.back_button);
        closeButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                onBackPressed();
            }
        });

        Button homeButton = findViewById(R.id.home);
        homeButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                onBackPressed();
            }
        });

        Button scanButton = findViewById(R.id.scan);
        scanButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                UiUtils.openScanner(HomeActivity.instance, BRConstants.SCANNER_REQUEST);
            }
        });

        Button convertButton = findViewById(R.id.currency_converter);
        convertButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                Intent intent = new Intent(MenuActivity.this, ConverterActivity.class);
                startActivity(intent);
                overridePendingTransition(R.anim.enter_from_bottom, R.anim.empty_300);
            }
        });

        Button merchantCodeButton = findViewById(R.id.merchant_code);
        merchantCodeButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                Intent intent = new Intent(MenuActivity.this, MerchantCodeActivity.class);
                startActivity(intent);
                overridePendingTransition(R.anim.enter_from_bottom, R.anim.empty_300);
            }
        });

        Button merchantsButton = findViewById(R.id.merchants);
        merchantsButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                UiUtils.startWebActivity(MenuActivity.this, "https://token.haladinar.io/wallet/merchant.html");
            }
        });

        Button buyHdnButton = findViewById(R.id.buyHdn);
        buyHdnButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                UiUtils.startWebActivity(MenuActivity.this, "https://haladinar.io/hdn/partner.html");
            }
        });

        Button settingsButton = findViewById(R.id.settings);
        settingsButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                Intent intent = new Intent(MenuActivity.this, SettingsActivity.class);
                intent.putExtra(SettingsActivity.EXTRA_MODE, SettingsActivity.MODE_SETTINGS);
                startActivity(intent);
                overridePendingTransition(R.anim.enter_from_bottom, R.anim.empty_300);
            }
        });

        Button faqButton = findViewById(R.id.faq);
        faqButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                UiUtils.startWebActivity(MenuActivity.this, "https://haladinar.io/hdn/resources.html");
            }
        });

        Button newsButton = findViewById(R.id.news);
        newsButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                UiUtils.startWebActivity(MenuActivity.this, "https://haladinar.io/hdn/news.html");
            }
        });

        Button contactButton = findViewById(R.id.contact);
        contactButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                UiUtils.startWebActivity(MenuActivity.this, "https://haladinar.io/hdn/contact.html");
            }
        });

        Button aboutButton = findViewById(R.id.about);
        aboutButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                UiUtils.startWebActivity(MenuActivity.this, "https://haladinar.io/hdn/about.html");
            }
        });

        TextView icon = findViewById(R.id.network_icon);
        TextView network = findViewById(R.id.network);
        if (BuildConfig.BITCOIN_TESTNET) {
            icon.setBackgroundResource(R.drawable.circle_orange);
            network.setText("You are running on Testnet");
        }
        else {
            icon.setBackgroundResource(R.drawable.circle_green);
            network.setText("You are running on Mainnet");
        }
    }

    @Override
    protected void onResume() {
        //call super on resume after the child's to allow for the mode to be detected
        super.onResume();
    }

    @Override
    protected void onPause() {
        super.onPause();
    }

    @Override
    public void onBackPressed() {
        super.onBackPressed();
        overridePendingTransition(R.anim.empty_300, R.anim.exit_to_left);
    }
}
