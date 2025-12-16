package com.haladinarwallet.presenter.activities;

import android.app.ActionBar;
import android.app.Fragment;
import android.app.FragmentManager;
import android.content.res.Resources;
import android.os.Bundle;
import android.support.v13.app.FragmentPagerAdapter;
import android.support.v4.view.ViewPager;
import android.util.SparseArray;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.GridLayout;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.haladinarwallet.R;
import com.haladinarwallet.presenter.activities.util.BRActivity;
import com.haladinarwallet.presenter.customviews.BRDialogView;
import com.haladinarwallet.presenter.fragments.FragmentPhraseWord;
import com.haladinarwallet.tools.animation.BRDialog;
import com.haladinarwallet.tools.animation.UiUtils;
import com.haladinarwallet.tools.manager.BRReportsManager;
import com.haladinarwallet.tools.security.PostAuth;
import com.haladinarwallet.tools.util.Utils;

import java.util.Locale;


public class PaperKeyActivity extends BRActivity {
    private static final String TAG = PaperKeyActivity.class.getName();

    private static final int NAVIGATION_BUTTONS_WEIGHT = 1;
    private static final float BUTTONS_LAYOUT_WEIGHT_SUM_DEFAULT = 2.0f;
    private static final float BUTTONS_LAYOUT_WEIGHT_SUM_SINGLE = 1.0f;

    private ViewPager mWordViewPager;
    private LinearLayout mRow1;
    private LinearLayout mRow2;
    private LinearLayout mRow3;
    private LinearLayout mRow4;
    private LinearLayout mRow5;
    private LinearLayout mRow6;
    private Button mNextButton;
    private Button mPreviousButton;
    private LinearLayout mButtonsLayout;
    private TextView mItemIndexTextView;
    private ImageButton mCloseImageButton;
    private SparseArray<String> mWordMap;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_paper_key);
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE);

        mWordViewPager = findViewById(R.id.phrase_words_pager);
        mWordViewPager.addOnPageChangeListener(new ViewPager.OnPageChangeListener() {
            @Override
            public void onPageScrolled(int position, float positionOffset, int positionOffsetPixels) {

            }

            @Override
            public void onPageSelected(int position) {
                updateItemIndexText();
                if (position == 0) {
                    setButtonEnabled(false);
                    updateNavigationButtons(false);
                } else {
                    setButtonEnabled(true);
                    updateNavigationButtons(true);
                }
            }

            @Override
            public void onPageScrollStateChanged(int state) {

            }
        });

        mRow1 = findViewById(R.id.row1);
        mRow2 = findViewById(R.id.row2);
        mRow3 = findViewById(R.id.row3);
        mRow4 = findViewById(R.id.row4);
        mRow5 = findViewById(R.id.row5);
        mRow6 = findViewById(R.id.row6);

        mNextButton = findViewById(R.id.next_button);
        mPreviousButton = findViewById(R.id.previous_button);
        mCloseImageButton = findViewById(R.id.close_button);
        mItemIndexTextView = findViewById(R.id.item_index_text);
        mButtonsLayout = findViewById(R.id.buttons_layout);
        updateNavigationButtons(false);

        mNextButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                updateWordView(true);
            }
        });

        mCloseImageButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                UiUtils.startBreadActivity(PaperKeyActivity.this, false);
                if (!isDestroyed()) finish();
            }
        });

        mPreviousButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                updateWordView(false);

            }
        });

        String cleanPhrase = getIntent().getExtras() == null ? null : getIntent().getStringExtra("phrase");
        mWordMap = new SparseArray<>();

        if (Utils.isNullOrEmpty(cleanPhrase)) {
            throw new IllegalArgumentException(TAG + ": cleanPhrase is null");
        }

        String[] wordArray = cleanPhrase.split(" ");

        if (cleanPhrase.charAt(cleanPhrase.length() - 1) == '\0') {
            BRDialog.showCustomDialog(this, getString(R.string.JailbreakWarnings_title),
                    getString(R.string.Alert_keystore_generic_android), getString(R.string.Button_ok), null, new BRDialogView.BROnClickListener() {
                        @Override
                        public void onClick(BRDialogView brDialogView) {
                            brDialogView.dismissWithAnimation();
                        }
                    }, null, null, 0);
            BRReportsManager.reportBug(new IllegalArgumentException("Paper Key error, please contact support at Haladinar: " + wordArray.length), true);
        } else {
            if (wordArray.length != 12) {
                BRReportsManager.reportBug(new IllegalArgumentException("Wrong number of paper keys: " + wordArray.length + ", lang: " + Locale.getDefault().getLanguage()), true);
            }
            // TODO: Show all 12 words instead of one by one
//            WordPagerAdapter adapter = new WordPagerAdapter(getFragmentManager());
//            adapter.setWords(wordArray);
//            mWordViewPager.setAdapter(adapter);
            for (int i = 0; i < wordArray.length; i++) {
                LinearLayout.LayoutParams layoutParams = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.MATCH_PARENT);
                layoutParams.leftMargin = Utils.getPixelsFromDps(this, 6);
                layoutParams.rightMargin = Utils.getPixelsFromDps(this, 6);
                layoutParams.topMargin = Utils.getPixelsFromDps(this, 6);
                layoutParams.bottomMargin = Utils.getPixelsFromDps(this, 6);
                layoutParams.weight = 1;
                View view = FragmentPhraseWord.getView(this, String.valueOf(i + 1) + ". " + wordArray[i]);
                switch (i / 2) {
                    case 0:
                        mRow1.addView(view, layoutParams);
                        break;
                    case 1:
                        mRow2.addView(view, layoutParams);
                        break;
                    case 2:
                        mRow3.addView(view, layoutParams);
                        break;
                    case 3:
                        mRow4.addView(view, layoutParams);
                        break;
                    case 4:
                        mRow5.addView(view, layoutParams);
                        break;
                    case 5:
                        mRow6.addView(view, layoutParams);
                        break;
                }
                mWordMap.append(i, wordArray[i]);
            }
            updateItemIndexText();
        }
    }

    /**
     * Show or hide the "Previous" button used to navigate the ViewPager.
     *
     * @param showPrevious
     */
    private void updateNavigationButtons(boolean showPrevious) {
        // TODO: We don't have both buttons, so don't need to update layout
//        LinearLayout.LayoutParams nextButtonParams = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT);
//
//        if (!showPrevious) {
//            mButtonsLayout.setWeightSum(BUTTONS_LAYOUT_WEIGHT_SUM_SINGLE);
//
//            nextButtonParams.weight = NAVIGATION_BUTTONS_WEIGHT;
//            nextButtonParams.gravity = Gravity.CENTER_HORIZONTAL;
//            nextButtonParams.setMargins((int) getResources().getDimension(R.dimen.margin), 0, (int) getResources().getDimension(R.dimen.margin), 0);
//            mNextButton.setLayoutParams(nextButtonParams);
//            mNextButton.setHeight((int) getResources().getDimension(R.dimen.large_button_height));
//
//            mPreviousButton.setVisibility(View.GONE);
//        } else {
//            mButtonsLayout.setWeightSum(BUTTONS_LAYOUT_WEIGHT_SUM_DEFAULT);
//
//            nextButtonParams.weight = NAVIGATION_BUTTONS_WEIGHT;
//            nextButtonParams.setMargins(0, 0, (int) getResources().getDimension(R.dimen.margin), 0);
//            mNextButton.setLayoutParams(nextButtonParams);
//            mNextButton.setHeight((int) getResources().getDimension(R.dimen.large_button_height));
//
//            LinearLayout.LayoutParams previousButtonParams = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT);
//            previousButtonParams.weight = NAVIGATION_BUTTONS_WEIGHT;
//            previousButtonParams.setMargins((int) getResources().getDimension(R.dimen.margin), 0, 0, 0);
//            mPreviousButton.setLayoutParams(previousButtonParams);
//            mPreviousButton.setVisibility(View.VISIBLE);
//            mPreviousButton.setHeight((int) getResources().getDimension(R.dimen.large_button_height));
//        }
    }

    private void updateWordView(boolean isNext) {
        // TODO: 'Next' is Paper Key Prove
        if (isNext) {
            PostAuth.getInstance().onPhraseProveAuth(this, false);
        }
//        int currentIndex = mWordViewPager.getCurrentItem();
//        if (isNext) {
//            setButtonEnabled(true);
//            if (currentIndex >= 11) {
//                PostAuth.getInstance().onPhraseProveAuth(this, false);
//            } else {
//                mWordViewPager.setCurrentItem(currentIndex + 1);
//            }
//        } else {
//            if (currentIndex <= 1) {
//                mWordViewPager.setCurrentItem(currentIndex - 1);
//                setButtonEnabled(false);
//            } else {
//                mWordViewPager.setCurrentItem(currentIndex - 1);
//            }
//        }
    }

    private void setButtonEnabled(boolean b) {
        Resources r = getResources();
        float px = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, b ? 8 : 0, r.getDisplayMetrics());
        mPreviousButton.setElevation(px);
        mPreviousButton.setEnabled(b);
    }

    private void updateItemIndexText() {
        String text = String.format(Locale.getDefault(), getString(R.string.WritePaperPhrase_step), mWordViewPager.getCurrentItem() + 1, mWordMap.size());
        mItemIndexTextView.setText(text);
    }

    @Override
    public void onBackPressed() {
        super.onBackPressed();
        overridePendingTransition(R.anim.enter_from_right, R.anim.exit_to_left);
    }

    private class WordPagerAdapter extends FragmentPagerAdapter {

        private String[] words;

        public WordPagerAdapter(FragmentManager fm) {
            super(fm);
        }

        public void setWords(String[] words) {
            this.words = words;
        }

        @Override
        public Fragment getItem(int pos) {
            return FragmentPhraseWord.newInstance(words[pos]);
        }

        @Override
        public int getCount() {
            return words == null ? 0 : words.length;
        }

    }
}
