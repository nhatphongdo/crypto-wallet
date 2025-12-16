package com.haladinarwallet.presenter.activities;

import android.os.Bundle;
import android.os.Handler;
import android.support.constraint.ConstraintLayout;
import android.support.constraint.ConstraintSet;
import android.support.transition.TransitionManager;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.SparseArray;
import android.view.KeyEvent;
import android.view.View;
import android.view.WindowManager;
import android.view.inputmethod.EditorInfo;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.TextView;

import com.haladinarwallet.R;
import com.haladinarwallet.presenter.activities.util.BRActivity;
import com.haladinarwallet.presenter.customviews.BRDialogView;
import com.haladinarwallet.presenter.interfaces.BROnSignalCompletion;
import com.haladinarwallet.tools.animation.UiUtils;
import com.haladinarwallet.tools.animation.BRDialog;
import com.haladinarwallet.tools.animation.SpringAnimator;
import com.haladinarwallet.tools.manager.BRReportsManager;
import com.haladinarwallet.tools.manager.BRSharedPrefs;
import com.haladinarwallet.tools.security.SmartValidator;
import com.haladinarwallet.tools.util.Utils;
import com.haladinarwallet.tools.util.Bip39Reader;
import java.util.Locale;
import java.util.Random;


public class PaperKeyProveActivity extends BRActivity {
    private static final String TAG = PaperKeyProveActivity.class.getName();
    private Button submit;
    private EditText wordEditFirst;
    private EditText wordEditSecond;
    private EditText wordEditThird;
    private TextView wordTextFirst;
    private TextView wordTextSecond;
    private TextView wordTextThird;
    private ImageView checkMark1;
    private ImageView checkMark2;
    private ImageView checkMark3;
    private SparseArray<String> sparseArrayWords = new SparseArray<>();
    public static boolean appVisible = false;
    private static PaperKeyProveActivity app;
    private ConstraintLayout constraintLayout;
    private ConstraintSet applyConstraintSet = new ConstraintSet();
    private ConstraintSet resetConstraintSet = new ConstraintSet();

    public static PaperKeyProveActivity getApp() {
        return app;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_paper_key_prove);
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE);

        submit = findViewById(R.id.button_submit);
        wordEditFirst = findViewById(R.id.word_edittext_first);
        wordEditSecond = findViewById(R.id.word_edittext_second);
        wordEditThird = findViewById(R.id.word_edittext_third);
        wordTextFirst = findViewById(R.id.word_number_first);
        wordTextSecond = findViewById(R.id.word_number_second);
        wordTextThird = findViewById(R.id.word_number_third);

        checkMark1 = findViewById(R.id.check_mark_1);
        checkMark2 = findViewById(R.id.check_mark_2);
        checkMark3 = findViewById(R.id.check_mark_3);

        wordEditFirst.addTextChangedListener(new BRTextWatcher());
        wordEditSecond.addTextChangedListener(new BRTextWatcher());
        wordEditThird.addTextChangedListener(new BRTextWatcher());

        constraintLayout = findViewById(R.id.constraintLayout);
        resetConstraintSet.clone(constraintLayout);
        applyConstraintSet.clone(constraintLayout);

        new Handler().postDelayed(new Runnable() {
            @Override
            public void run() {

                TransitionManager.beginDelayedTransition(constraintLayout);
                applyConstraintSet.setMargin(R.id.word_number_first, ConstraintSet.TOP, 16);
                applyConstraintSet.setMargin(R.id.line1, ConstraintSet.TOP, 16);
                applyConstraintSet.setMargin(R.id.line2, ConstraintSet.TOP, 16);
                applyConstraintSet.setMargin(R.id.line3, ConstraintSet.TOP, 16);
                applyConstraintSet.setMargin(R.id.word_number_second, ConstraintSet.TOP, 16);
                applyConstraintSet.setMargin(R.id.word_number_third, ConstraintSet.TOP, 16);
                applyConstraintSet.applyTo(constraintLayout);

            }
        }, 500);

        wordEditThird.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override
            public boolean onEditorAction(TextView textView, int id, KeyEvent keyEvent) {
                if (id == R.id.submit || id == EditorInfo.IME_NULL) {
                    submit.performClick();
                    return true;
                }
                return false;
            }
        });

        submit.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;

                if (isWordCorrect(1) && isWordCorrect(2) && isWordCorrect(3)) {
                    Utils.hideKeyboard(PaperKeyProveActivity.this);
                    BRSharedPrefs.putPhraseWroteDown(PaperKeyProveActivity.this, true);
                    UiUtils.showBreadSignal(PaperKeyProveActivity.this, getString(R.string.Alerts_paperKeySet), getString(R.string.Alerts_paperKeySetSubheader), R.drawable.ic_check_mark_white, new BROnSignalCompletion() {
                        @Override
                        public void onComplete() {
                            UiUtils.startBreadActivity(PaperKeyProveActivity.this, false);
                            overridePendingTransition(R.anim.enter_from_right, R.anim.exit_to_left);
                            finishAffinity();
                        }
                    });
                } else {

                    if (!isWordCorrect(1)) {
                        wordEditFirst.setTextColor(getColor(R.color.red_text));
                        SpringAnimator.failShakeAnimation(PaperKeyProveActivity.this, wordEditFirst);
                    }

                    if (!isWordCorrect(2)) {
                        wordEditSecond.setTextColor(getColor(R.color.red_text));
                        SpringAnimator.failShakeAnimation(PaperKeyProveActivity.this, wordEditSecond);
                    }

                    if (!isWordCorrect(3)) {
                        wordEditThird.setTextColor(getColor(R.color.red_text));
                        SpringAnimator.failShakeAnimation(PaperKeyProveActivity.this, wordEditThird);
                    }
                }

            }
        });
        String cleanPhrase = null;

        cleanPhrase = getIntent().getExtras() == null ? null : getIntent().getStringExtra("phrase");

        if (Utils.isNullOrEmpty(cleanPhrase)) {
            throw new RuntimeException(TAG + ": cleanPhrase is null");
        }

        String wordArray[] = cleanPhrase.split(" ");

        if (wordArray.length == 12 && cleanPhrase.charAt(cleanPhrase.length() - 1) == '\0') {
            BRDialog.showCustomDialog(this, getString(R.string.JailbreakWarnings_title),
                    getString(R.string.Alert_keystore_generic_android), getString(R.string.Button_ok), null, new BRDialogView.BROnClickListener() {
                        @Override
                        public void onClick(BRDialogView brDialogView) {
                            brDialogView.dismissWithAnimation();
                        }
                    }, null, null, 0);
            BRReportsManager.reportBug(new IllegalArgumentException("Paper Key error, please contact support at Haladinar"), false);
        } else {
            randomWordsSetUp(wordArray);

        }

        ImageButton backButton = findViewById(R.id.back_button);
        backButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                onBackPressed();
            }
        });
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

    private void randomWordsSetUp(String[] words) {
        final Random random = new Random();
        int n = random.nextInt(10) + 1;

        sparseArrayWords.append(n, words[n]);

        while (sparseArrayWords.get(n) != null) {
            n = random.nextInt(10) + 1;
        }

        sparseArrayWords.append(n, words[n]);

        while (sparseArrayWords.get(n) != null) {
            n = random.nextInt(10) + 1;
        }

        sparseArrayWords.append(n, words[n]);

        wordTextFirst.setText(String.format(Locale.getDefault(), getString(R.string.ConfirmPaperPhrase_word), (sparseArrayWords.keyAt(0) + 1)));
        wordTextSecond.setText(String.format(Locale.getDefault(), getString(R.string.ConfirmPaperPhrase_word), (sparseArrayWords.keyAt(1) + 1)));
        wordTextThird.setText(String.format(Locale.getDefault(), getString(R.string.ConfirmPaperPhrase_word), (sparseArrayWords.keyAt(2) + 1)));

    }

    private boolean isWordCorrect(int position) {
        if (position == 1) {
            String edit = Bip39Reader.cleanWord(wordEditFirst.getText().toString());
            return SmartValidator.isWordValid(PaperKeyProveActivity.this, edit) && edit.equalsIgnoreCase(sparseArrayWords.get(sparseArrayWords.keyAt(0)));
        } else if (position == 2) {
            String edit = Bip39Reader.cleanWord(wordEditSecond.getText().toString());
            return SmartValidator.isWordValid(PaperKeyProveActivity.this, edit) && edit.equalsIgnoreCase(sparseArrayWords.get(sparseArrayWords.keyAt(1)));
        } else {
            String edit = Bip39Reader.cleanWord(wordEditThird.getText().toString());
            return SmartValidator.isWordValid(PaperKeyProveActivity.this, edit) && edit.equalsIgnoreCase(sparseArrayWords.get(sparseArrayWords.keyAt(2)));
        }
    }

    @Override
    protected void onSaveInstanceState(Bundle outState) {
    }

    private void validateWord(EditText view) {
        String word = view.getText().toString();
        boolean valid = SmartValidator.isWordValid(this, word);
        view.setTextColor(getColor(valid ? R.color.white : R.color.red_text));
//        if (!valid)
//            SpringAnimator.failShakeAnimation(this, view);
        if (isWordCorrect(1)) {
            checkMark1.setVisibility(View.VISIBLE);
        } else {
            checkMark1.setVisibility(View.INVISIBLE);
        }

        if (isWordCorrect(2)) {
            checkMark2.setVisibility(View.VISIBLE);
        } else {
            checkMark2.setVisibility(View.INVISIBLE);
        }

        if (isWordCorrect(3)) {
            checkMark3.setVisibility(View.VISIBLE);
        } else {
            checkMark3.setVisibility(View.INVISIBLE);
        }
    }

    private class BRTextWatcher implements TextWatcher {

        @Override
        public void beforeTextChanged(CharSequence s, int start, int count, int after) {

        }

        @Override
        public void onTextChanged(CharSequence s, int start, int before, int count) {
            validateWord(wordEditFirst);
            validateWord(wordEditSecond);
            validateWord(wordEditThird);
        }

        @Override
        public void afterTextChanged(Editable s) {

        }
    }

}
