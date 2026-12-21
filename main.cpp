#include <iostream>
#include <cmath>
#include <string>
#include <vector>
#include <iomanip>
#include <fstream>
using namespace std;

// TIP To <b>Run</b> code, press <shortcut actionId="Run"/> or click the <icon src="AllIcons.Actions.Execute"/> icon in the gutter.
double f_a(double x) {
    double result=pow(x,3)-5*pow(x,2)+11*x-15;
    return result;
}
double f_b(double x) {
    return exp(-x)-3*x;
}
double f_c(double x) {
    return pow(x-3,3);
}
double f_d(double x) {
    return atan(x-3);
}
double g_x(double (*f)(double), double x, double c) {
    double result=x-f(x)/c;
    return result;
}

struct Result {
    double root;
    int iterations;
    double step;
    double residual;
    string status;
    vector<double> steps;
};

Result FixedPoint(double (*f)(double), double a, double c,double epcilon=1e-9, int maxit=200) {
    double gx;
    vector<double> steps;
    if (c==0) {
        return {NAN, 0, NAN, NAN, "failed", steps};
    }
    for (int i=1; i<=maxit; i++) {
        gx=g_x(f,a,c);
        steps.push_back(abs(gx-a));
        if (!isfinite(gx) || abs(gx)>1e12) {
            return {gx, i, abs(gx-a), abs(f(gx)), "diverged", steps};
        }
        if (f(gx)==0 || abs(gx-a)<epcilon) {
            return {gx, i, abs(gx-a), abs(f(gx)), "converged", steps};
        }
        a=gx;
    }
    cout<<"couldn't find a root ";
    return {a, maxit, steps.back(), abs(f(a)), "max_iter", steps};
};

Result bisection(double (*f)(double),double a,double b,double epcilon=1e-9,int maxit=200) {
    double fa;
    double fb;
    double rs;
    double ls;
    double mp;
    double c = NAN;
    double step = NAN;
    vector<double> steps;
    if (f(a)==0) {
        return {a, 0, NAN, 0, "converged", steps};
    };
    if (f(b)==0) {
        return {b, 0, NAN, 0, "converged", steps};
    };
    if (f(a)<0) {
         fa=f(a);
         fb=f(b);
        rs=a;
        ls=b;
    }
    else {
         fa=f(b);
         fb=f(a);
        rs=b;
        ls=a;
    }
    if ((fa<0)==(fb<0)) {
        cout<<"Error!"<<endl;
        return {NAN, 0, NAN, NAN, "no_bracket", steps};
    }
    for (int i=1; i<=maxit; i++) {
        c=(rs+ls)/2;
        double fc=f(c);
        if (i>1) {
            step=abs(c-mp);
        }
        steps.push_back(step);
        if (fc==0 || (i>1 && abs(c-mp)<epcilon)) {
            return {c, i, step, abs(fc), "converged", steps};
        }
        mp=c;
        if (fc<0) {
            rs=c;
        }
        else {
            ls=c;
        }

    }
    cout<<"couldn't find a root ";
    return {c, maxit, step, abs(f(c)), "max_iter", steps};
}

void resultout(const Result& result) {
    cout<<endl;
    cout<<result.root<<endl;
    cout<<result.iterations<<endl;
    cout<<result.step<<endl;
    cout<<result.residual<<endl;
    cout<<result.status<<endl;
}

void saveResult(ofstream& file, const string& problem,const string& method, const Result& result) {
    file << problem << ","
         << method << ","
         << result.root << ","
         << result.iterations << ",";

    if (isnan(result.step)) {
        file << "-";
    }
    else {
        file << result.step;
    }

    file << ","
         << result.residual << ","
         << result.status << endl;

    static ofstream history("steps.csv");

    if (history.tellp()==0) {
        history << setprecision(16);
        history << "Problem,Method,Iteration,Step\n";
    }

    for (int i=0; i<result.steps.size(); i++) {
        if (isfinite(result.steps[i])) {
            history << problem << ","
                    << method << ","
                    << i+1 << ","
                    << result.steps[i] << endl;
        }
    }
}

int main(){
    cout<<setprecision(16);
    cout<<"P1 with bisection: "<<endl;
    resultout(bisection(f_a,1.5,5));
    cout<< "P1 with fixed point: " <<endl;
    resultout(FixedPoint(f_a,4.2, 8));
    cout<<"P2 with bisection: "<<endl;
    resultout(bisection(f_b,0,1));
    cout<<"P2 with fixed point: "<<endl;
    resultout(FixedPoint(f_b,0.5, -3));
    cout<<"P3 with bisection: "<<endl;
    resultout(bisection(f_c,2,4.5));
    cout<<"P3 with fixed point: "<<endl;
    resultout(FixedPoint(f_c,4.5, 1));
    cout<<"P4 with bisection: "<<endl;
    resultout(bisection(f_d,-1,9));
    cout<<"P4 with fixed point: "<<endl;
    resultout(FixedPoint(f_d,5, 1));

    ofstream file("results.csv");

    file << setprecision(16);
    file << "Problem,Method,Root,Iterations,Step,Residual,Status\n";

    saveResult(file,"P1","Bisection",bisection(f_a,1.5,5));
    saveResult(file,"P1","FixedPoint",FixedPoint(f_a,4.2,8));

    saveResult(file,"P2","Bisection",bisection(f_b,0,1));
    saveResult(file,"P2","FixedPoint",FixedPoint(f_b,0.5,-3));

    saveResult(file,"P3","Bisection",bisection(f_c,2,4.5));
    saveResult(file,"P3","FixedPoint",FixedPoint(f_c,4.5,1));

    saveResult(file,"P4","Bisection",bisection(f_d,-1,9));
    saveResult(file,"P4","FixedPoint",FixedPoint(f_d,5,1));

    file.close();
    return 0;
}
